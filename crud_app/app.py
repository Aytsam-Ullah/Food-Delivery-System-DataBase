import argparse
import json
import os
import re
import subprocess
import sys
from datetime import datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, unquote, urlparse


APP_DIR = Path(__file__).resolve().parent
STATIC_DIR = APP_DIR / "static"
SQLPLUS_DEFAULT = r"C:\oraclexe\app\oracle\product\11.2.0\server\bin\sqlplus.exe"
NULL_TOKEN = "<<NULL>>"
SAFE_IDENTIFIER = re.compile(r"^[A-Za-z][A-Za-z0-9_]*$")


DB_CONFIG = {
    "username": os.environ.get("ORACLE_USER", ""),
    "password": os.environ.get("ORACLE_PASSWORD", ""),
    "dsn": os.environ.get("ORACLE_DSN", "localhost:1521/XE"),
    "schema": os.environ.get("ORACLE_SCHEMA", "HR"),
}


TABLES = [
    {
        "name": "app_user",
        "label": "Users",
        "pk": ["user_id"],
        "sequence": "app_user_seq",
        "columns": [
            {"name": "user_id", "type": "number", "required": True},
            {"name": "full_name", "type": "text", "required": True},
            {"name": "email", "type": "text", "required": True},
            {"name": "phone", "type": "text", "required": True},
            {"name": "password_hash", "type": "text", "required": True},
            {"name": "user_type", "type": "text", "required": True, "choices": ["CUSTOMER", "OWNER", "ADMIN"]},
            {"name": "created_at", "type": "date", "required": True},
            {"name": "status", "type": "text", "required": True, "choices": ["ACTIVE", "BLOCKED", "DELETED"]},
        ],
    },
    {
        "name": "delivery_zone",
        "label": "Delivery Zones",
        "pk": ["zone_id"],
        "sequence": "delivery_zone_seq",
        "columns": [
            {"name": "zone_id", "type": "number", "required": True},
            {"name": "zone_name", "type": "text", "required": True},
            {"name": "base_delivery_fee", "type": "number", "required": True},
            {"name": "surge_multiplier", "type": "number", "required": True},
            {"name": "max_delivery_minutes", "type": "number", "required": True},
        ],
    },
    {
        "name": "customer",
        "label": "Customers",
        "pk": ["customer_id"],
        "columns": [
            {"name": "customer_id", "type": "number", "required": True},
            {"name": "default_zone_id", "type": "number", "required": False},
            {"name": "delivery_address", "type": "text", "required": True},
            {"name": "loyalty_points", "type": "number", "required": True},
            {"name": "membership_level", "type": "text", "required": True, "choices": ["BRONZE", "SILVER", "GOLD", "PLATINUM"]},
        ],
    },
    {
        "name": "restaurant_owner",
        "label": "Restaurant Owners",
        "pk": ["owner_id"],
        "columns": [
            {"name": "owner_id", "type": "number", "required": True},
            {"name": "business_license_no", "type": "text", "required": True},
            {"name": "support_contact", "type": "text", "required": True},
        ],
    },
    {
        "name": "restaurant",
        "label": "Restaurants",
        "pk": ["restaurant_id"],
        "sequence": "restaurant_seq",
        "columns": [
            {"name": "restaurant_id", "type": "number", "required": True},
            {"name": "owner_id", "type": "number", "required": True},
            {"name": "zone_id", "type": "number", "required": True},
            {"name": "restaurant_name", "type": "text", "required": True},
            {"name": "cuisine_type", "type": "text", "required": True},
            {"name": "opening_time", "type": "text", "required": True},
            {"name": "closing_time", "type": "text", "required": True},
            {"name": "avg_prep_minutes", "type": "number", "required": True},
            {"name": "is_active", "type": "number", "required": True, "choices": ["1", "0"]},
            {"name": "rating_cache", "type": "number", "required": True},
        ],
    },
    {
        "name": "menu_category",
        "label": "Menu Categories",
        "pk": ["category_id"],
        "sequence": "menu_category_seq",
        "columns": [
            {"name": "category_id", "type": "number", "required": True},
            {"name": "category_name", "type": "text", "required": True},
            {"name": "description", "type": "text", "required": False},
        ],
    },
    {
        "name": "menu_item",
        "label": "Menu Items",
        "pk": ["item_id"],
        "sequence": "menu_item_seq",
        "columns": [
            {"name": "item_id", "type": "number", "required": True},
            {"name": "restaurant_id", "type": "number", "required": True},
            {"name": "category_id", "type": "number", "required": False},
            {"name": "item_name", "type": "text", "required": True},
            {"name": "price", "type": "number", "required": True},
            {"name": "prep_minutes", "type": "number", "required": True},
            {"name": "is_veg", "type": "number", "required": True, "choices": ["1", "0"]},
            {"name": "spice_level", "type": "text", "required": True, "choices": ["NONE", "MILD", "MEDIUM", "HOT", "EXTREME"]},
            {"name": "is_available", "type": "number", "required": True, "choices": ["1", "0"]},
        ],
    },
    {
        "name": "rider",
        "label": "Riders",
        "pk": ["rider_id"],
        "sequence": "rider_seq",
        "columns": [
            {"name": "rider_id", "type": "number", "required": True},
            {"name": "full_name", "type": "text", "required": True},
            {"name": "phone", "type": "text", "required": True},
            {"name": "vehicle_type", "type": "text", "required": True, "choices": ["BIKE", "CAR", "CYCLE"]},
            {"name": "zone_id", "type": "number", "required": False},
            {"name": "rating_cache", "type": "number", "required": True},
            {"name": "current_status", "type": "text", "required": True, "choices": ["AVAILABLE", "BUSY", "OFFLINE", "SUSPENDED"]},
            {"name": "joined_on", "type": "date", "required": True},
        ],
    },
    {
        "name": "customer_order",
        "label": "Customer Orders",
        "pk": ["order_id"],
        "sequence": "customer_order_seq",
        "columns": [
            {"name": "order_id", "type": "number", "required": True},
            {"name": "customer_id", "type": "number", "required": True},
            {"name": "restaurant_id", "type": "number", "required": True},
            {"name": "rider_id", "type": "number", "required": False},
            {"name": "delivery_zone_id", "type": "number", "required": False},
            {"name": "order_datetime", "type": "date", "required": True},
            {"name": "delivery_address", "type": "text", "required": True},
            {"name": "order_status", "type": "text", "required": True, "choices": ["PENDING", "ACCEPTED", "PREPARING", "PICKED_UP", "DELIVERED", "CANCELLED"]},
            {"name": "subtotal_amount", "type": "number", "required": True},
            {"name": "delivery_fee", "type": "number", "required": True},
            {"name": "discount_amount", "type": "number", "required": True},
            {"name": "total_amount", "type": "number", "required": True},
            {"name": "promised_minutes", "type": "number", "required": True},
            {"name": "delivered_at", "type": "date", "required": False},
            {"name": "payment_status", "type": "text", "required": True, "choices": ["UNPAID", "PAID", "REFUNDED", "FAILED"]},
        ],
    },
    {
        "name": "order_item",
        "label": "Order Items",
        "pk": ["order_id", "item_id"],
        "columns": [
            {"name": "order_id", "type": "number", "required": True},
            {"name": "item_id", "type": "number", "required": True},
            {"name": "quantity", "type": "number", "required": True},
            {"name": "unit_price", "type": "number", "required": True},
            {"name": "special_note", "type": "text", "required": False},
        ],
    },
    {
        "name": "payment",
        "label": "Payments",
        "pk": ["payment_id"],
        "sequence": "payment_seq",
        "columns": [
            {"name": "payment_id", "type": "number", "required": True},
            {"name": "order_id", "type": "number", "required": True},
            {"name": "payment_method", "type": "text", "required": True, "choices": ["CASH", "CARD", "WALLET", "EASYPAISA"]},
            {"name": "amount_paid", "type": "number", "required": True},
            {"name": "payment_status", "type": "text", "required": True, "choices": ["PENDING", "PAID", "REFUNDED", "FAILED"]},
            {"name": "paid_at", "type": "date", "required": False},
            {"name": "transaction_ref", "type": "text", "required": False},
        ],
    },
    {
        "name": "coupon",
        "label": "Coupons",
        "pk": ["coupon_id"],
        "sequence": "coupon_seq",
        "columns": [
            {"name": "coupon_id", "type": "number", "required": True},
            {"name": "coupon_code", "type": "text", "required": True},
            {"name": "description", "type": "text", "required": False},
            {"name": "discount_type", "type": "text", "required": True, "choices": ["PERCENT", "FLAT"]},
            {"name": "discount_value", "type": "number", "required": True},
            {"name": "min_order_amount", "type": "number", "required": True},
            {"name": "start_date", "type": "date", "required": True},
            {"name": "end_date", "type": "date", "required": True},
            {"name": "max_uses", "type": "number", "required": True},
            {"name": "active_flag", "type": "number", "required": True, "choices": ["1", "0"]},
        ],
    },
    {
        "name": "order_coupon",
        "label": "Order Coupons",
        "pk": ["order_id", "coupon_id"],
        "columns": [
            {"name": "order_id", "type": "number", "required": True},
            {"name": "coupon_id", "type": "number", "required": True},
            {"name": "discount_applied", "type": "number", "required": True},
        ],
    },
    {
        "name": "rating",
        "label": "Ratings",
        "pk": ["rating_id"],
        "sequence": "rating_seq",
        "columns": [
            {"name": "rating_id", "type": "number", "required": True},
            {"name": "order_id", "type": "number", "required": True},
            {"name": "customer_id", "type": "number", "required": True},
            {"name": "restaurant_id", "type": "number", "required": True},
            {"name": "rider_id", "type": "number", "required": False},
            {"name": "restaurant_stars", "type": "number", "required": True},
            {"name": "rider_stars", "type": "number", "required": False},
            {"name": "review_text", "type": "text", "required": False},
            {"name": "rating_date", "type": "date", "required": True},
        ],
    },
    {
        "name": "order_status_history",
        "label": "Status History",
        "pk": ["status_history_id"],
        "sequence": "status_history_seq",
        "columns": [
            {"name": "status_history_id", "type": "number", "required": True},
            {"name": "order_id", "type": "number", "required": True},
            {"name": "old_status", "type": "text", "required": False, "choices": ["PENDING", "ACCEPTED", "PREPARING", "PICKED_UP", "DELIVERED", "CANCELLED"]},
            {"name": "new_status", "type": "text", "required": True, "choices": ["PENDING", "ACCEPTED", "PREPARING", "PICKED_UP", "DELIVERED", "CANCELLED"]},
            {"name": "changed_by", "type": "text", "required": True},
            {"name": "changed_at", "type": "date", "required": True},
            {"name": "note", "type": "text", "required": False},
        ],
    },
]

TABLE_BY_NAME = {table["name"]: table for table in TABLES}


class AppError(Exception):
    pass


def ensure_oracle_net_override():
    override = APP_DIR / "oracle_net_override"
    override.mkdir(exist_ok=True)
    sqlnet = override / "sqlnet.ora"
    if not sqlnet.exists():
        sqlnet.write_text(
            "SQLNET.AUTHENTICATION_SERVICES = (NONE)\n"
            "NAMES.DIRECTORY_PATH = (EZCONNECT, TNSNAMES)\n",
            encoding="ascii",
        )
    return str(override)


def sqlplus_path():
    configured = os.environ.get("ORACLE_SQLPLUS")
    if configured:
        return configured
    if Path(SQLPLUS_DEFAULT).exists():
        return SQLPLUS_DEFAULT
    return "sqlplus"


def validate_identifier(value, label):
    if not value or not SAFE_IDENTIFIER.match(value):
        raise AppError(f"Invalid {label}: {value!r}")
    return value.upper()


def schema_name():
    return validate_identifier(DB_CONFIG.get("schema") or DB_CONFIG.get("username") or "HR", "schema")


def qualified_table(table_name):
    if table_name not in TABLE_BY_NAME:
        raise AppError("Unknown table.")
    return f"{schema_name()}.{table_name.upper()}"


def connect_script(sql_body):
    username = DB_CONFIG.get("username", "").strip()
    password = DB_CONFIG.get("password", "")
    dsn = DB_CONFIG.get("dsn", "").strip() or "localhost:1521/XE"
    if not username or not password:
        raise AppError("Oracle username and password are required. Use the connection panel first.")
    if '"' in username or '"' in password or "\n" in username or "\n" in password:
        raise AppError("Username/password cannot contain quotes or new lines for SQL*Plus mode.")
    return (
        f'CONNECT {username}/"{password}"@{dsn}\n'
        "SET DEFINE OFF\n"
        "SET ECHO OFF\n"
        "SET VERIFY OFF\n"
        "SET FEEDBACK OFF\n"
        "SET HEADING OFF\n"
        "SET PAGESIZE 0\n"
        "SET LINESIZE 32767\n"
        "SET TRIMSPOOL ON\n"
        f"{sql_body}\n"
        "EXIT;\n"
    )


def run_sql(sql_body, allow_markers=False):
    env = os.environ.copy()
    env["TNS_ADMIN"] = ensure_oracle_net_override()
    proc = subprocess.run(
        [sqlplus_path(), "-S", "/nolog"],
        input=connect_script(sql_body),
        text=True,
        capture_output=True,
        env=env,
        timeout=30,
    )
    output = (proc.stdout or "") + (proc.stderr or "")
    if "ORA-" in output or "SP2-" in output or proc.returncode not in (0,):
        cleaned = "\n".join(line.strip() for line in output.splitlines() if line.strip())
        raise AppError(cleaned or "SQL*Plus command failed.")
    if allow_markers:
        return output
    return output.strip()


def table_columns(table):
    return table["columns"]


def column_by_name(table, name):
    for column in table_columns(table):
        if column["name"] == name:
            return column
    raise AppError(f"Unknown column: {name}")


def select_value_expression(column):
    name = column["name"].upper()
    if column["type"] == "date":
        raw = f"TO_CHAR({name}, 'YYYY-MM-DD HH24:MI:SS')"
    elif column["type"] == "number":
        raw = f"TRIM(TO_CHAR({name}))"
    else:
        raw = f"REPLACE(REPLACE(REPLACE({name}, CHR(13), ' '), CHR(10), ' '), CHR(9), ' ')"
    return f"NVL({raw}, '{NULL_TOKEN}')"


def query_table(table_name, limit):
    table = TABLE_BY_NAME.get(table_name)
    if not table:
        raise AppError("Unknown table.")
    limit = max(1, min(int(limit or 50), 200))
    cols = [c["name"].upper() for c in table_columns(table)]
    exprs = [select_value_expression(c) for c in table_columns(table)]
    row_expr = (" || CHR(9) || ").join(exprs)
    order_cols = ", ".join(c.upper() for c in table["pk"])
    col_sql = ", ".join(cols)
    sql = (
        "PROMPT __FD_BEGIN__\n"
        f"SELECT {row_expr} FROM (\n"
        f"  SELECT {col_sql} FROM {qualified_table(table_name)} ORDER BY {order_cols}\n"
        f") WHERE ROWNUM <= {limit};\n"
        "PROMPT __FD_END__"
    )
    output = run_sql(sql, allow_markers=True)
    rows = []
    inside = False
    for line in output.splitlines():
        stripped = line.strip()
        if stripped == "__FD_BEGIN__":
            inside = True
            continue
        if stripped == "__FD_END__":
            inside = False
            continue
        if inside and stripped:
            values = line.rstrip("\r\n").split("\t")
            row = {}
            for column, value in zip(table_columns(table), values):
                row[column["name"]] = None if value == NULL_TOKEN else value
            rows.append(row)
    return {"columns": table_columns(table), "rows": rows, "limit": limit}


def table_count(table_name):
    sql = (
        "PROMPT __FD_BEGIN__\n"
        f"SELECT TRIM(TO_CHAR(COUNT(*))) FROM {qualified_table(table_name)};\n"
        "PROMPT __FD_END__"
    )
    output = run_sql(sql, allow_markers=True)
    for line in output.splitlines():
        stripped = line.strip()
        if stripped and stripped not in ("__FD_BEGIN__", "__FD_END__"):
            return int(stripped)
    return 0


def sql_literal(column, value, use_sequence=False):
    if use_sequence:
        return use_sequence + ".NEXTVAL"
    if value is None or value == "":
        return "NULL"
    if column["type"] == "number":
        text = str(value).strip()
        if not re.match(r"^-?\d+(\.\d+)?$", text):
            raise AppError(f"{column['name']} must be a number.")
        return text
    if column["type"] == "date":
        text = str(value).strip().replace("T", " ")
        if len(text) == 10:
            text += " 00:00:00"
        elif len(text) == 16:
            text += ":00"
        try:
            datetime.strptime(text, "%Y-%m-%d %H:%M:%S")
        except ValueError:
            raise AppError(f"{column['name']} must use YYYY-MM-DD or YYYY-MM-DD HH:MI:SS.")
        return f"TO_DATE('{text}', 'YYYY-MM-DD HH24:MI:SS')"
    escaped = str(value).replace("'", "''")
    return f"'{escaped}'"


def where_clause(table, pk_values):
    parts = []
    for pk in table["pk"]:
        column = column_by_name(table, pk)
        if pk not in pk_values:
            raise AppError(f"Missing primary key field: {pk}")
        parts.append(f"{pk.upper()} = {sql_literal(column, pk_values[pk])}")
    return " AND ".join(parts)


def create_row(table_name, values):
    table = TABLE_BY_NAME.get(table_name)
    if not table:
        raise AppError("Unknown table.")
    cols = []
    vals = []
    for column in table_columns(table):
        name = column["name"]
        value = values.get(name)
        seq = None
        if table.get("sequence") and name in table["pk"] and (value is None or value == ""):
            seq = table["sequence"]
        cols.append(name.upper())
        vals.append(sql_literal(column, value, use_sequence=seq))
    sql = (
        f"INSERT INTO {qualified_table(table_name)} ({', '.join(cols)})\n"
        f"VALUES ({', '.join(vals)});\n"
        "COMMIT;"
    )
    run_sql(sql)
    return {"ok": True, "message": "Row inserted."}


def update_row(table_name, pk_values, values):
    table = TABLE_BY_NAME.get(table_name)
    if not table:
        raise AppError("Unknown table.")
    assignments = []
    for column in table_columns(table):
        name = column["name"]
        if name in table["pk"] or name not in values:
            continue
        assignments.append(f"{name.upper()} = {sql_literal(column, values.get(name))}")
    if not assignments:
        raise AppError("No editable fields were provided.")
    sql = (
        f"UPDATE {qualified_table(table_name)}\n"
        f"SET {', '.join(assignments)}\n"
        f"WHERE {where_clause(table, pk_values)};\n"
        "COMMIT;"
    )
    run_sql(sql)
    return {"ok": True, "message": "Row updated."}


def delete_row(table_name, pk_values):
    table = TABLE_BY_NAME.get(table_name)
    if not table:
        raise AppError("Unknown table.")
    sql = (
        f"DELETE FROM {qualified_table(table_name)}\n"
        f"WHERE {where_clause(table, pk_values)};\n"
        "COMMIT;"
    )
    run_sql(sql)
    return {"ok": True, "message": "Row deleted."}


def test_connection(payload):
    DB_CONFIG["username"] = payload.get("username", "").strip()
    DB_CONFIG["password"] = payload.get("password", "")
    DB_CONFIG["dsn"] = payload.get("dsn", "localhost:1521/XE").strip() or "localhost:1521/XE"
    DB_CONFIG["schema"] = payload.get("schema", DB_CONFIG["username"]).strip() or DB_CONFIG["username"]
    validate_identifier(DB_CONFIG["schema"], "schema")
    sql = (
        "PROMPT __FD_BEGIN__\n"
        "SELECT USER FROM dual;\n"
        "PROMPT __FD_END__"
    )
    output = run_sql(sql, allow_markers=True)
    connected_as = ""
    for line in output.splitlines():
        stripped = line.strip()
        if stripped and stripped not in ("__FD_BEGIN__", "__FD_END__"):
            connected_as = stripped
    return {"ok": True, "connected_as": connected_as, "schema": DB_CONFIG["schema"].upper()}


def json_response(handler, status, payload):
    data = json.dumps(payload).encode("utf-8")
    handler.send_response(status)
    handler.send_header("Content-Type", "application/json; charset=utf-8")
    handler.send_header("Content-Length", str(len(data)))
    handler.end_headers()
    handler.wfile.write(data)


class CrudHandler(BaseHTTPRequestHandler):
    server_version = "FoodDeliveryCRUD/1.0"

    def log_message(self, fmt, *args):
        print("%s - %s" % (self.address_string(), fmt % args))

    def read_json(self):
        length = int(self.headers.get("Content-Length", "0"))
        if length == 0:
            return {}
        return json.loads(self.rfile.read(length).decode("utf-8"))

    def do_GET(self):
        try:
            parsed = urlparse(self.path)
            if parsed.path == "/":
                return self.serve_file(STATIC_DIR / "index.html")
            if parsed.path.startswith("/static/"):
                rel = unquote(parsed.path[len("/static/"):])
                return self.serve_file(STATIC_DIR / rel)
            if parsed.path == "/api/config":
                public_config = {
                    "username": DB_CONFIG.get("username", ""),
                    "dsn": DB_CONFIG.get("dsn", "localhost:1521/XE"),
                    "schema": DB_CONFIG.get("schema", "HR"),
                    "has_password": bool(DB_CONFIG.get("password")),
                }
                return json_response(self, 200, {"tables": TABLES, "config": public_config})
            if parsed.path.startswith("/api/tables/"):
                table_name = parsed.path.split("/")[-1]
                params = parse_qs(parsed.query)
                limit = params.get("limit", ["50"])[0]
                data = query_table(table_name, limit)
                data["count"] = table_count(table_name)
                return json_response(self, 200, data)
            return json_response(self, 404, {"error": "Not found."})
        except Exception as exc:
            return json_response(self, 400, {"error": str(exc)})

    def do_POST(self):
        try:
            parsed = urlparse(self.path)
            payload = self.read_json()
            if parsed.path == "/api/connect":
                return json_response(self, 200, test_connection(payload))
            if parsed.path.startswith("/api/tables/"):
                table_name = parsed.path.split("/")[-1]
                return json_response(self, 200, create_row(table_name, payload.get("values", {})))
            return json_response(self, 404, {"error": "Not found."})
        except Exception as exc:
            return json_response(self, 400, {"error": str(exc)})

    def do_PUT(self):
        try:
            parsed = urlparse(self.path)
            payload = self.read_json()
            if parsed.path.startswith("/api/tables/"):
                table_name = parsed.path.split("/")[-1]
                return json_response(self, 200, update_row(table_name, payload.get("pk", {}), payload.get("values", {})))
            return json_response(self, 404, {"error": "Not found."})
        except Exception as exc:
            return json_response(self, 400, {"error": str(exc)})

    def do_DELETE(self):
        try:
            parsed = urlparse(self.path)
            payload = self.read_json()
            if parsed.path.startswith("/api/tables/"):
                table_name = parsed.path.split("/")[-1]
                return json_response(self, 200, delete_row(table_name, payload.get("pk", {})))
            return json_response(self, 404, {"error": "Not found."})
        except Exception as exc:
            return json_response(self, 400, {"error": str(exc)})

    def serve_file(self, path):
        path = Path(path).resolve()
        if not str(path).startswith(str(STATIC_DIR.resolve())) or not path.exists() or path.is_dir():
            return json_response(self, 404, {"error": "File not found."})
        mime = "text/plain"
        if path.suffix == ".html":
            mime = "text/html"
        elif path.suffix == ".css":
            mime = "text/css"
        elif path.suffix == ".js":
            mime = "application/javascript"
        data = path.read_bytes()
        self.send_response(200)
        self.send_header("Content-Type", f"{mime}; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)


def main():
    parser = argparse.ArgumentParser(description="Food Delivery Platform CRUD app for Oracle 11g XE.")
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=5080)
    args = parser.parse_args()
    server = ThreadingHTTPServer((args.host, args.port), CrudHandler)
    if sys.stdout:
        print(f"Food Delivery CRUD app running at http://{args.host}:{args.port}")
        print("Press Ctrl+C to stop.")
    server.serve_forever()


if __name__ == "__main__":
    main()
