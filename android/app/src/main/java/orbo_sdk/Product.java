package orbo_sdk;

import org.json.JSONObject;

import java.util.Iterator;

public class Product {
    private String productId;
    private String productName;
    private String batchNumber;
    private double mrp;
    private int actualQty;
    private int scannedQty;
    private String scanStatus;
    private String packageType;
    private String expiryDate;
    private String invoiceId;
    private int shipperUom;
    private int boxUom;
    private int stripUom;
    private String division;
    private String barcode1;
    private String barcode2;
    private String optional1;
    private String optional2;
    private String mfgDate;

    // Constructor from JSONObject
    public Product(JSONObject json) {
        this.productId = json.optString("product_id", "");
        this.productName = json.optString("product_name", "");
        this.batchNumber = json.optString("batch_number", "");
        this.mrp = json.optDouble("mrp", 0.0);
        this.actualQty = json.optInt("actual_qty", 0);
        this.scannedQty = json.optInt("scanned_qty", 0);
        this.scanStatus = json.optString("scan_status", "");
        this.packageType = json.optString("package_type", "");
        this.expiryDate = json.optString("expiry_date", "");
        this.invoiceId = json.optString("invoice_id", "");
        this.shipperUom = json.optInt("shipper_uom", 0);
        this.boxUom = json.optInt("box_uom", 0);
        this.stripUom = json.optInt("strip_uom", 0);
        this.division = json.optString("division", "");
        this.barcode1 = json.optString("barcode1", "");
        this.barcode2 = json.optString("barcode2", "");
        this.optional1 = json.optString("optional1", "");
        this.optional2 = json.optString("optional2", "");
        this.mfgDate = json.optString("mfg_date", "");
    }

    // Convert back to JSONObject
    public JSONObject toJson() {
        JSONObject json = new JSONObject();
        try {
            json.put("product_id", productId);
            json.put("product_name", productName);
            json.put("batch_number", batchNumber);
            json.put("mrp", mrp);
            json.put("actual_qty", actualQty);
            json.put("scanned_qty", scannedQty);
            json.put("scan_status", scanStatus);
            json.put("package_type", packageType);
            json.put("expiry_date", expiryDate);
            json.put("invoice_id", invoiceId);
            json.put("shipper_uom", shipperUom);
            json.put("box_uom", boxUom);
            json.put("strip_uom", stripUom);
            json.put("division", division);
            json.put("barcode1", barcode1);
            json.put("barcode2", barcode2);
            json.put("optional1", optional1);
            json.put("optional2", optional2);
            json.put("mfg_date", mfgDate);
        } catch (Exception ignored) {
        }
        return json;
    }

    // Getter and Setter for scannedQty
    public int getScannedQty() {
        return scannedQty;
    }

    public void setScannedQty(int scannedQty) {
        this.scannedQty = scannedQty;
    }

    public void setScanStatus(String scanStatus) {
        this.scanStatus = scanStatus;
    }

    public void setPackageType(String packageType) {
        this.packageType = packageType;
    }


    public void setBoxUom(int boxUom) {
        this.boxUom = boxUom;
    }

    public void setShipperUom(int shipperUom) {
        this.shipperUom = shipperUom;
    }

    public void incrementScannedQty() {
        this.scannedQty++;
    }

    // Other getters (you can generate them if needed)
    public String getProductName() {
        return productName;
    }

    public String getBatchNumber() {
        return batchNumber;
    }

    public double getMrp() {
        return mrp;
    }

    public int getActualQty() {
        return actualQty;
    }

    public int getBoxUom() {
        return boxUom;
    }

    public int getShipperUom() {
        return shipperUom;
    }

    public int getStripUom() {
        return stripUom;
    }
}
