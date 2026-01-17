import time
import requests

BASE_URL = "http://localhost:8000"


def wait_service():
    for _ in range(20):
        try:
            r = requests.get(f"{BASE_URL}/health", timeout=1)
            if r.status_code == 200:
                return True
        except Exception:
            time.sleep(1)
    return False


def main():
    if not wait_service():
        raise SystemExit("service not ready")

    print("service is ready")

    r = requests.post(f"{BASE_URL}/orders/1/items", json={"product_id": 1, "quantity": 1})
    print("status", r.status_code)
    print("body", r.text)


if __name__ == "__main__":
    main()
