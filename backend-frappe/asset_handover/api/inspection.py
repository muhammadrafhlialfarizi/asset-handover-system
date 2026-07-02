import frappe
import json
from frappe.utils import today


@frappe.whitelist()
def get_inspection_list(handover_name=None):
    filters = {}
    if handover_name:
        filters["handover_form"] = handover_name

    forms = frappe.get_all(
        "Device Inspection Form",
        filters=filters,
        fields=[
            "name", "handover_form", "device",
            "inspection_date", "overall_result", "inspector",
        ],
        order_by="creation desc"
    )
    return forms


@frappe.whitelist()
def get_inspection_detail(inspection_name):
    doc = frappe.get_doc("Device Inspection Form", inspection_name)
    return doc.as_dict()


@frappe.whitelist()
def create_inspection(handover_form, device, inspection_date=None, inspector=None):
    doc = frappe.new_doc("Device Inspection Form")
    doc.handover_form = handover_form
    doc.device = device
    doc.inspection_date = inspection_date or today()
    doc.inspector = inspector or frappe.session.user
    doc.insert(ignore_permissions=False)
    frappe.db.commit()
    return {"inspection_name": doc.name, "status": "created"}


@frappe.whitelist()
def save_inspection_results(inspection_name, results, overall_result):
    """
    Simpan hasil pengisian tiap poin inspeksi.
    results bisa berupa JSON string (dari Flutter via jsonEncode)
    atau list Python (dari Postman/curl).
    """
    doc = frappe.get_doc("Device Inspection Form", inspection_name)

    # Parse results dengan aman
    if isinstance(results, str):
        try:
            result_list = json.loads(results)
        except (json.JSONDecodeError, ValueError):
            frappe.throw(
                "Format data hasil inspeksi tidak valid.",
                frappe.ValidationError
            )
    elif isinstance(results, list):
        result_list = results
    else:
        frappe.throw("Parameter 'results' harus berupa list.", frappe.ValidationError)

    if not result_list:
        frappe.throw("Hasil inspeksi tidak boleh kosong.", frappe.ValidationError)

    if not overall_result:
        frappe.throw("Hasil keseluruhan wajib diisi.", frappe.ValidationError)

    # Update tiap baris child table berdasarkan point_name
    updated = 0
    for row in doc.inspection_results:
        for r in result_list:
            if row.point_name == r.get("point_name"):
                row.result = r.get("result", "")
                row.notes = r.get("notes", "")
                updated += 1
                break

    doc.overall_result = overall_result
    doc.save(ignore_permissions=False)
    frappe.db.commit()

    return {
        "inspection_name": doc.name,
        "overall_result": doc.overall_result,
        "points_updated": updated,
        "status": "saved"
    }
