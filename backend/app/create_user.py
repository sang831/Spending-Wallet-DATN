import argparse
import getpass
import re

from app.api.routes.auth import create_user
from app.services.auth import hash_password


def main() -> None:
    parser = argparse.ArgumentParser(description="Tạo tài khoản đăng nhập cho ứng dụng.")
    parser.add_argument("--email", required=True)
    parser.add_argument("--name", required=True, dest="display_name")
    args = parser.parse_args()
    email = args.email.strip().lower()
    if not re.fullmatch(r"[^\s@]+@[^\s@]+\.[^\s@]+", email):
        parser.error("Email không hợp lệ.")
    password = getpass.getpass("Mật khẩu (tối thiểu 12 ký tự): ")
    if len(password) < 12:
        parser.error("Mật khẩu cần tối thiểu 12 ký tự.")
    if password != getpass.getpass("Nhập lại mật khẩu: "):
        parser.error("Hai mật khẩu không khớp.")
    try:
        create_user(email, args.display_name, hash_password(password))
    except ValueError as exc:
        parser.error(str(exc))
    print(f"Đã tạo tài khoản {email}.")


if __name__ == "__main__":
    main()
