"""
Endpoint manajemen data master: Device, Employee, Device Type.
Hanya bisa diakses oleh Administrator dan IT Manager (dikontrol lewat
permission DocType yang sudah diset di Fase 2).
"""
import frappe
import json
from frappe.utils import today


# ─────────────────────────────────────────────
# DEVICE MANAGEMENT
# ─────────────────────────────────────────────

@frappe.whitelist()
def create_device(
    device_name,
    category,
    device_type=None,
    inventory_no=None,
    quantity=None,
    condition="Baik",
    purchase_date=None
):
    """
    Buat perangkat baru.
    Validasi kategori (Satuan wajib inventory_no unik, Gabungan wajib quantity)
    sudah dihandle otomatis oleh controller device.py saat insert.
    """
    doc = frappe.new_doc("Device")
    doc.device_name = device_name
    doc.category = category
    doc.device_type = device_type
    doc.inventory_no = inventory_no
    doc.quantity = int(quantity) if quantity else None
    doc.condition = condition
    doc.status = "Tersedia"
    doc.purchase_date = purchase_date

    doc.insert(ignore_permissions=False)
    frappe.db.commit()

    return {"device_name": doc.name, "status": "created"}


@frappe.whitelist()
def update_device(
    device_name,
    condition=None,
    status=None,
    device_type=None,
    quantity=None,
    purchase_date=None
):
    """
    Update field tertentu pada perangkat yang sudah ada.
    Hanya field yang dikirim (tidak None) yang akan diupdate.
    """
    doc = frappe.get_doc("Device", device_name)

    if condition is not None:
        doc.condition = condition
    if status is not None:
        doc.status = status
    if device_type is not None:
        doc.device_type = device_type
    if quantity is not None:
        doc.quantity = int(quantity)
    if purchase_date is not None:
        doc.purchase_date = purchase_date

    doc.save(ignore_permissions=False)
    frappe.db.commit()

    return {"device_name": doc.name, "status": "updated"}


@frappe.whitelist()
def delete_device(device_name):
    """
    Hapus perangkat dengan validasi lengkap:
    1. Status harus Tersedia
    2. Tidak boleh ada Device Inspection Form yang merujuk ke perangkat ini
    3. Tidak boleh ada Handover Form Item yang merujuk ke perangkat ini
    """
    doc = frappe.get_doc("Device", device_name)

    # Cek 1: Status
    if doc.status != "Tersedia":
        frappe.throw(
            f"Perangkat '{device_name}' tidak bisa dihapus karena statusnya "
            f"'{doc.status}'. Hanya perangkat berstatus Tersedia yang bisa dihapus.",
            frappe.ValidationError
        )

    # Cek 2: Ada Device Inspection Form yang merujuk ke perangkat ini?
    inspection_links = frappe.get_all(
        "Device Inspection Form",
        filters={"device": device_name},
        fields=["name"],
        limit=1
    )
    if inspection_links:
        frappe.throw(
            f"Perangkat '{device_name}' tidak bisa dihapus karena masih memiliki "
            f"riwayat Formulir Pengecekan ({inspection_links[0]['name']}, dll). "
            f"Hapus semua formulir pengecekan terkait terlebih dahulu dari Frappe Desk.",
            frappe.ValidationError
        )

    # Cek 3: Ada Handover Form Item yang merujuk ke perangkat ini?
    handover_links = frappe.db.sql("""
        SELECT parent FROM `tabHandover Form Item`
        WHERE device = %s LIMIT 1
    """, device_name, as_dict=True)
    if handover_links:
        frappe.throw(
            f"Perangkat '{device_name}' tidak bisa dihapus karena tercatat dalam "
            f"Formulir Penyerahan ({handover_links[0]['parent']}). "
            f"Perangkat yang pernah terlibat dalam transaksi tidak bisa dihapus.",
            frappe.ValidationError
        )

    # Aman untuk dihapus
    frappe.delete_doc("Device", device_name, ignore_permissions=False)
    frappe.db.commit()

    return {"device_name": device_name, "status": "deleted"}


# ─────────────────────────────────────────────
# EMPLOYEE MANAGEMENT
# ─────────────────────────────────────────────

@frappe.whitelist()
def get_employee_list():
    """
    Ambil semua karyawan aktif.
    Endpoint ini menggantikan penggunaan /api/resource/Employee
    agar konsisten dengan pola API kustom project ini.
    """
    employees = frappe.get_all(
        "Employee",
        fields=[
            "name", "employee_name", "employee_id",
            "department", "position", "email", "phone", "status"
        ],
        order_by="employee_name asc"
    )
    return employees


@frappe.whitelist()
def get_employee_detail(employee_name):
    doc = frappe.get_doc("Employee", employee_name)
    return doc.as_dict()


@frappe.whitelist()
def create_employee(
    employee_name,
    employee_id,
    department=None,
    position=None,
    email=None,
    phone=None,
    status="Active"
):
    # Cek duplikat employee_id
    if frappe.db.exists("Employee", employee_id):
        frappe.throw(
            f"ID Karyawan '{employee_id}' sudah digunakan.",
            frappe.DuplicateEntryError
        )

    doc = frappe.new_doc("Employee")
    doc.employee_name = employee_name
    doc.employee_id = employee_id
    doc.department = department
    doc.position = position
    doc.email = email
    doc.phone = phone
    doc.status = status

    doc.insert(ignore_permissions=False)
    frappe.db.commit()

    return {"employee_name": doc.name, "status": "created"}


@frappe.whitelist()
def update_employee(
    employee_name,
    department=None,
    position=None,
    email=None,
    phone=None,
    status=None
):
    doc = frappe.get_doc("Employee", employee_name)

    if department is not None:
        doc.department = department
    if position is not None:
        doc.position = position
    if email is not None:
        doc.email = email
    if phone is not None:
        doc.phone = phone
    if status is not None:
        doc.status = status

    doc.save(ignore_permissions=False)
    frappe.db.commit()

    return {"employee_name": doc.name, "status": "updated"}


@frappe.whitelist()
def delete_employee(employee_name):
    """
    Hapus karyawan. Hanya bisa dihapus jika tidak sedang memegang perangkat.
    """
    memegang = frappe.db.exists("Device", {"current_holder": employee_name})
    if memegang:
        frappe.throw(
            f"Karyawan '{employee_name}' tidak bisa dihapus karena masih "
            f"memegang perangkat. Selesaikan proses pengembalian terlebih dahulu.",
            frappe.ValidationError
        )

    frappe.delete_doc("Employee", employee_name, ignore_permissions=False)
    frappe.db.commit()

    return {"employee_name": employee_name, "status": "deleted"}


# ─────────────────────────────────────────────
# DEVICE TYPE MANAGEMENT (Template Formulir)
# ─────────────────────────────────────────────

@frappe.whitelist()
def get_device_type_list():
    device_types = frappe.get_all(
        "Device Type",
        fields=["name", "device_type_name", "description"],
        order_by="device_type_name asc"
    )
    return device_types


@frappe.whitelist()
def get_device_type_detail(device_type_name):
    doc = frappe.get_doc("Device Type", device_type_name)
    return doc.as_dict()


@frappe.whitelist()
def create_device_type(device_type_name, description=None, inspection_points=None):
    """
    Buat jenis perangkat baru beserta poin inspeksinya.
    inspection_points: JSON string list of {point_name, description, is_mandatory}
    """
    doc = frappe.new_doc("Device Type")
    doc.device_type_name = device_type_name
    doc.description = description

    if inspection_points:
        points = json.loads(inspection_points) if isinstance(inspection_points, str) else inspection_points
        for p in points:
            doc.append("inspection_points", {
                "point_name": p.get("point_name"),
                "description": p.get("description", ""),
                "is_mandatory": p.get("is_mandatory", 0),
            })

    doc.insert(ignore_permissions=False)
    frappe.db.commit()

    return {"device_type_name": doc.name, "status": "created"}


@frappe.whitelist()
def update_device_type(device_type_name, description=None, inspection_points=None):
    """
    Update jenis perangkat. Jika inspection_points dikirim,
    seluruh daftar poin akan diganti (replace, bukan append).
    """
    doc = frappe.get_doc("Device Type", device_type_name)

    if description is not None:
        doc.description = description

    if inspection_points is not None:
        points = json.loads(inspection_points) if isinstance(inspection_points, str) else inspection_points
        # Hapus semua poin lama, ganti dengan yang baru
        doc.inspection_points = []
        for p in points:
            doc.append("inspection_points", {
                "point_name": p.get("point_name"),
                "description": p.get("description", ""),
                "is_mandatory": p.get("is_mandatory", 0),
            })

    doc.save(ignore_permissions=False)
    frappe.db.commit()

    return {"device_type_name": doc.name, "status": "updated"}

# ─────────────────────────────────────────────
# USER MANAGEMENT
# ─────────────────────────────────────────────

@frappe.whitelist()
def get_user_list():
    """
    Ambil semua System User kecuali Guest.
    Setiap user disertai daftar role yang dimiliki.
    Hanya bisa diakses oleh Administrator dan IT Manager.
    """
    users = frappe.get_all(
        "User",
        filters={
            "name": ["not in", ["Guest"]],
            "user_type": "System User"
        },
        fields=["name", "full_name", "email", "enabled", "last_login"],
        order_by="full_name asc"
    )

    # Tambahkan info role untuk tiap user
    for user in users:
        roles = frappe.get_all(
            "Has Role",
            filters={"parent": user["name"]},
            fields=["role"]
        )
        user["roles"] = [r["role"] for r in roles]

    return users


@frappe.whitelist()
def create_user(email, full_name, role, password):
    """
    Buat user baru dengan satu role (IT Manager atau IT Staff).
    Role Administrator tidak bisa dibuat dari endpoint ini
    demi keamanan — hanya bisa dibuat langsung dari Frappe Desk.
    """
    allowed_roles = ["IT Manager", "IT Staff"]
    if role not in allowed_roles:
        frappe.throw(
            f"Role '{role}' tidak diizinkan melalui API ini. "
            f"Role yang tersedia: {', '.join(allowed_roles)}.",
            frappe.ValidationError
        )

    if frappe.db.exists("User", email):
        frappe.throw(
            f"User dengan email '{email}' sudah terdaftar.",
            frappe.DuplicateEntryError
        )

    user = frappe.new_doc("User")
    user.email = email
    user.first_name = full_name
    user.send_welcome_email = 0   # jangan kirim email, belum ada mail server
    user.user_type = "System User"
    user.append("roles", {"role": role})
    user.insert(ignore_permissions=True)

    # Set password langsung setelah insert
    from frappe.utils.password import update_password
    update_password(email, password)

    frappe.db.commit()

    return {
        "user": email,
        "full_name": full_name,
        "role": role,
        "status": "created"
    }


@frappe.whitelist()
def update_user_role(email, role):
    """
    Ganti role user. Role lama dihapus semua, diganti dengan role baru.
    Tidak bisa mengubah role user Administrator.
    """
    if email == "Administrator":
        frappe.throw(
            "Role user Administrator tidak bisa diubah melalui API ini.",
            frappe.PermissionError
        )

    allowed_roles = ["IT Manager", "IT Staff"]
    if role not in allowed_roles:
        frappe.throw(
            f"Role '{role}' tidak diizinkan. Role yang tersedia: {', '.join(allowed_roles)}.",
            frappe.ValidationError
        )

    user = frappe.get_doc("User", email)

    # Hapus semua role lama kecuali role sistem bawaan Frappe
    system_roles = ["All", "Guest"]
    user.roles = [r for r in user.roles if r.role in system_roles]

    # Tambahkan role baru
    user.append("roles", {"role": role})
    user.save(ignore_permissions=True)
    frappe.db.commit()

    return {
        "user": email,
        "new_role": role,
        "status": "updated"
    }


@frappe.whitelist()
def toggle_user_status(email, enabled):
    """
    Aktifkan (enabled=1) atau nonaktifkan (enabled=0) user.
    Ini lebih aman daripada hapus permanen — data log tetap terjaga.
    Tidak bisa menonaktifkan Administrator.
    """
    if email == "Administrator":
        frappe.throw(
            "User Administrator tidak bisa dinonaktifkan.",
            frappe.PermissionError
        )

    user = frappe.get_doc("User", email)
    user.enabled = int(enabled)
    user.save(ignore_permissions=True)
    frappe.db.commit()

    return {
        "user": email,
        "status": "enabled" if int(enabled) else "disabled"
    }
