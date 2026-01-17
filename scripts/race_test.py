import threading
import requests

BASE_URL = "http://localhost:8000"


def add_item(order_id: int, product_id: int, qty: int):
    url = f"{BASE_URL}/orders/{order_id}/items"
    data = {"product_id": product_id, "quantity": qty}
    r = requests.post(url, json=data)
    print("status", r.status_code, r.text)


if __name__ == "__main__":
    t1 = threading.Thread(target=add_item, args=(1, 1, 2))
    t2 = threading.Thread(target=add_item, args=(1, 1, 2))

    t1.start()
    t2.start()

    t1.join()
    t2.join()
