# Certificates

```text
certs/<env>/ca/root-ca.crt            CA nội bộ
certs/<env>/<service>/fullchain.pem   cert của service + CA
certs/<env>/<service>/privkey.pem     private key
```

> **Chỉ dùng làm ví dụ cho lab.** Private key ở đây được commit công khai, không mã hoá.
> Không dùng cho môi trường thật và không thêm `root-ca.crt` này vào trust store của máy cá nhân.

Đường dẫn gốc là biến `certs_dir` trong `inventories/<env>/group_vars/all.yaml`.

## Tạo lại cert

Chạy trong thư mục `ansible/`. Lệnh ghi đè toàn bộ cert cũ; key của CA bị xoá sau khi ký.

```bash
bash certs/gen-lab-certs.sh prod lab.internal
```

## Dùng cert thật

Thay `fullchain.pem` và `privkey.pem` của service, sau đó mã hoá key trước khi commit:

```bash
ansible-vault encrypt certs/prod/gitlab/privkey.pem
```
