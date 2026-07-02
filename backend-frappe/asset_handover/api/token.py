import frappe
from frappe.utils import now_datetime, add_days


# ─────────────────────────────────────────────
# Endpoint untuk IT Manager/Staff
# ─────────────────────────────────────────────

@frappe.whitelist()
def generate_token(handover_name, expires_days=7):
    """
    Generate One-Time Link token untuk satu formulir penyerahan.
    Token ini yang akan dikirim ke karyawan (via email/WhatsApp).
    IT Manager/Staff memanggil endpoint ini setelah membuat Handover Form.
    Flutter: POST /api/method/asset_handover.api.token.generate_token
    Body: { handover_name, expires_days (opsional, default 7) }
    """
    # Cek apakah handover form ada
    if not frappe.db.exists("Device Handover Form", handover_name):
        frappe.throw(f"Formulir Penyerahan '{handover_name}' tidak ditemukan.")

    # Cek apakah sudah ada token aktif untuk formulir ini
    existing = frappe.db.get_value(
        "Form Access Token",
        {
            "reference_doctype": "Device Handover Form",
            "reference_name": handover_name,
            "is_used": 0,
            "expires_on": [">", now_datetime()]
        },
        "token"
    )
    if existing:
        # Kembalikan token yang sudah ada daripada generate baru
        return {
            "token": existing,
            "url": f"/handover-form?token={existing}",
            "status": "existing"
        }

    # Buat token baru
    token_doc = frappe.new_doc("Form Access Token")
    token_doc.reference_doctype = "Device Handover Form"
    token_doc.reference_name = handover_name
    token_doc.expires_on = add_days(now_datetime(), int(expires_days))
    token_doc.insert(ignore_permissions=True)
    frappe.db.commit()

    return {
        "token": token_doc.token,
        "url": f"/handover-form?token={token_doc.token}",
        "status": "created"
    }


# ─────────────────────────────────────────────
# Endpoint untuk Karyawan (allow_guest=True)
# ─────────────────────────────────────────────

@frappe.whitelist(allow_guest=True)
def validate_token(token):
    """
    Validasi One-Time Link token dari karyawan.
    Jika valid, kembalikan data formulir penyerahan + daftar perangkat.
    Karyawan membuka URL: https://asset.localhost/handover-form?token=xxx
    Flutter membaca query param lalu panggil endpoint ini.
    Flutter: GET /api/method/asset_handover.api.token.validate_token?token=xxx
    """
    token_doc = _get_valid_token(token)

    handover = frappe.get_doc("Device Handover Form", token_doc.reference_name)
    employee = frappe.get_doc("Employee", handover.employee)

    # Ambil detail tiap perangkat dalam transaksi
    device_list = []
    for item in handover.devices:
        device = frappe.get_doc("Device", item.device)
        device_list.append({
            "device": item.device,
            "device_name": device.device_name,
            "device_type": device.device_type,
            "inventory_no": device.inventory_no,
            "condition_before": item.condition_before,
            "notes": item.notes,
        })

    return {
        "handover_name": handover.name,
        "transaction_type": handover.transaction_type,
        "transaction_date": str(handover.transaction_date),
        "employee_name": employee.employee_name,
        "employee_id": employee.employee_id,
        "devices": device_list,
    }


@frappe.whitelist(allow_guest=True)
def submit_employee_form(token, signature_image):
    """
    Karyawan submit formulir: simpan tanda tangan digital dan tandai token sudah dipakai.
    signature_image: string base64 dari gambar tanda tangan (dikirim dari Flutter)
    Flutter: POST /api/method/asset_handover.api.token.submit_employee_form
    Body: { token, signature_image }
    """
    token_doc = _get_valid_token(token)

    handover = frappe.get_doc("Device Handover Form", token_doc.reference_name)

    # Cek status dokumen sebelum mencoba edit
    if handover.docstatus == 2:
        frappe.throw(
            "Formulir ini sudah dibatalkan dan tidak dapat ditandatangani. "
            "Hubungi tim IT untuk mendapatkan formulir baru.",
            frappe.PermissionError
        )

    if handover.docstatus == 1:
        frappe.throw(
            "Formulir ini sudah diproses sebelumnya.",
            frappe.PermissionError
        )

    # Simpan tanda tangan dan waktu tanda tangan
    handover.employee_signature = signature_image
    handover.signed_on = now_datetime()
    handover.status = "Selesai"
    handover.save(ignore_permissions=True)

    # Tandai token sudah dipakai — tidak bisa diakses ulang
    token_doc.is_used = 1
    token_doc.save(ignore_permissions=True)

    frappe.db.commit()

    return {
        "handover_name": handover.name,
        "status": "signed",
        "signed_on": str(handover.signed_on)
    }


# ─────────────────────────────────────────────
# Helper internal (tidak diekspos sebagai endpoint)
# ─────────────────────────────────────────────

def _get_valid_token(token):
    """
    Cari token di database, validasi belum dipakai dan belum expired.
    Raise error yang jelas jika tidak valid.
    Fungsi ini dipakai internal oleh validate_token dan submit_employee_form.
    """
    token_doc = frappe.db.get_value(
        "Form Access Token",
        {"token": token},
        ["name", "is_used", "expires_on", "reference_name"],
        as_dict=True
    )

    if not token_doc:
        frappe.throw(
            "Token tidak ditemukan. Pastikan link yang kamu gunakan sudah benar.",
            frappe.DoesNotExistError
        )

    if token_doc.is_used:
        frappe.throw(
            "Token ini sudah pernah digunakan dan tidak dapat dipakai kembali.",
            frappe.PermissionError
        )

    if now_datetime() > token_doc.expires_on:
        frappe.throw(
            "Token sudah kedaluwarsa. Minta link baru kepada tim IT.",
            frappe.PermissionError
        )

    return frappe.get_doc("Form Access Token", token_doc.name)
