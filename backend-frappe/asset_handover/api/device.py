import frappe


@frappe.whitelist()
def get_device_list():
    """
    Ambil semua perangkat beserta status terbaru.
    Diakses oleh: Administrator, IT Manager, IT Staff
    Flutter: GET /api/method/asset_handover.api.device.get_device_list
    """
    devices = frappe.get_all(
        "Device",
        fields=[
            "name",
            "device_name",
            "category",
            "device_type",
            "inventory_no",
            "quantity",
            "condition",
            "status",
            "current_holder",
        ],
        order_by="creation desc"
    )
    return devices


@frappe.whitelist()
def get_device_detail(device_name):
    """
    Ambil detail satu perangkat berdasarkan name (ID dokumen).
    Diakses oleh: Administrator, IT Manager, IT Staff
    Flutter: GET /api/method/asset_handover.api.device.get_device_detail?device_name=DEV-2026-001
    """
    device = frappe.get_doc("Device", device_name)
    return device.as_dict()
