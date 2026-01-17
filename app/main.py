from fastapi import FastAPI, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import select
import time

from app.db.session import SessionLocal, engine
from app.db.base import Base
from app.models.models import Product, OrderItem, Order


app = FastAPI()


def wait_db_ready(retries: int = 10, delay: int = 1):
    for _ in range(retries):
        try:
            with engine.connect() as conn:
                conn.execute(select(1))
            return
        except Exception:
            time.sleep(delay)
    raise RuntimeError("DB is not ready")


wait_db_ready()
Base.metadata.create_all(bind=engine)


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/orders/{order_id}/items")
def add_product_to_order(order_id: int, product_id: int, quantity: int):
    db: Session = SessionLocal()

    try:
        order = db.execute(
            select(Order).where(Order.id == order_id)
        ).scalars().first()

        if not order:
            raise HTTPException(status_code=404, detail="Order not found")

        product = db.execute(
            select(Product).where(Product.id == product_id).with_for_update()
        ).scalars().first()

        if not product:
            raise HTTPException(status_code=404, detail="Product not found")

        if product.quantity < quantity:
            raise HTTPException(status_code=400, detail="Not enough product quantity")

        order_item = db.execute(
            select(OrderItem)
            .where(OrderItem.order_id == order_id, OrderItem.product_id == product_id)
            .with_for_update()
        ).scalars().first()

        if order_item:
            order_item.quantity += quantity
        else:
            order_item = OrderItem(
                order_id=order_id,
                product_id=product_id,
                quantity=quantity,
                price_at_order=product.price,
            )
            db.add(order_item)

        product.quantity -= quantity

        db.commit()
        return {"status": "ok"}

    except:
        db.rollback()
        raise

    finally:
        db.close()

