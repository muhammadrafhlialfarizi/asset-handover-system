import frappe
from frappe.utils import today


@frappe.whitelist()
def get_handover_list():
    """
    Ambil semua formulir penyerahan/penerimaan.
    Flutter: GET /api/method/asset_handover.api.handover.get_handover_list
    """
    forms = frappe.get_all(
        "Device Handover Form",
        fields=[
            "name",
            "transaction_type",
            "employee",
            "transaction_date",
            "status",
            "docstatus",
        ],
        order_by="creation desc"
    )
    return forms


@frappe.whitelist()
def get_handover_detail(handover_name):
    """
    Ambil detail formulir penyerahan beserta daftar perangkat di dalamnya.
    Flutter: GET /api/method/asset_handover.api.handover.get_handover_detail?handover_name=HANDOVER-2026-00001
    """
    doc = frappe.get_doc("Device Handover Form", handover_name)

    # Ambil data employee untuk ditampilkan di Flutter
    employee = frappe.get_doc("Employee", doc.employee)

    result = doc.as_dict()
    result["employee_name"] = employee.employee_name
    result["employee_id"] = employee.employee_id
    result["employee_email"] = employee.email

    return result


@frappe.whitelist()
def create_handover(transaction_type, employee, transaction_date=None, devices=None):
    """
    Buat formulir penyerahan baru dari Flutter.
    devices: list of dict, contoh: [{"device": "DEV-2026-001", "condition_before": "Baik"}]
    Flutter: POST /api/method/asset_handover.api.handover.create_handover
    Body (JSON): { transaction_type, employee, devices: [...] }
    """
    import json

    doc = frappe.new_doc("Device Handover Form")
    doc.transaction_type = transaction_type
    doc.employee = employee
    doc.transaction_date = transaction_date or today()
    doc.status = "Draft"
    doc.created_by_user = frappe.session.user

    if devices:
        device_list = json.loads(devices) if isinstance(devices, str) else devices
        for item in device_list:
            doc.append("devices", {
                "device": item.get("device"),
                "condition_before": item.get("condition_before", ""),
                "notes": item.get("notes", ""),
            })

    doc.insert(ignore_permissions=False)
    frappe.db.commit()

    return {"handover_name": doc.name, "status": "created"}


@frappe.whitelist()
def submit_handover(handover_name):
    """
    Submit formulir penyerahan (ubah dari Draft ke Submitted).
    Hanya IT Manager yang punya hak submit (sesuai permission).
    Flutter: POST /api/method/asset_handover.api.handover.submit_handover
    Body: { handover_name }
    """
    doc = frappe.get_doc("Device Handover Form", handover_name)
    doc.submit()
    frappe.db.commit()

    return {"handover_name": doc.name, "status": "submitted"}
