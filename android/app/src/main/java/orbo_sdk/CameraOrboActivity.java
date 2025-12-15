package orbo_sdk;

import static com.e.orbocropmodule.OrboUtils.drawBoxRects;
import static com.e.orbocropmodule.OrboUtils.getCenterBox;
import static com.e.orbocropmodule.OrboUtils.getCroppedBitmapFromCurrentBox;
import static com.e.orbocropmodule.OrboUtils.rotateBitmap;

import com.allscan.invoiceverification.invoice_verification_mobile.MainActivity;
import com.google.android.material.bottomsheet.BottomSheetDialog;

import org.json.JSONException;
import org.json.JSONObject;

import android.annotation.SuppressLint;
import android.app.Dialog;
import android.content.Context;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Color;
import android.graphics.Rect;
import android.graphics.YuvImage;
import android.graphics.drawable.ColorDrawable;
import android.media.MediaPlayer;
import android.os.AsyncTask;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.view.Gravity;
import android.view.View;
import android.view.Window;
import android.view.WindowManager;
import android.view.animation.Animation;
import android.view.animation.AnimationSet;
import android.view.animation.AnimationUtils;
import android.view.inputmethod.InputMethodManager;
import android.widget.Button;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.RadioGroup;
import android.widget.RelativeLayout;
import android.widget.TextView;
import android.widget.Toast;

import androidx.annotation.NonNull;
import androidx.appcompat.app.AlertDialog;
import androidx.appcompat.app.AppCompatActivity;

import com.bumptech.glide.Glide;
import com.bumptech.glide.load.engine.DiskCacheStrategy;
import com.e.orbocropmodule.Box;
import com.e.orbocropmodule.LimitedArrayDeque;
import com.e.orbocropmodule.MedBarResult;
import com.e.orbocropmodule.OcrEngine;
import com.e.orbocropmodule.OfflineResult;
import com.e.orbocropmodule.OrboDet;
import com.allscan.invoiceverification.invoice_verification_mobile.R;
import com.google.mlkit.vision.barcode.BarcodeScanner;
import com.google.mlkit.vision.barcode.BarcodeScannerOptions;
import com.google.mlkit.vision.barcode.BarcodeScanning;
import com.google.mlkit.vision.barcode.common.Barcode;
import com.google.mlkit.vision.common.InputImage;
import com.otaliastudios.cameraview.CameraListener;
import com.otaliastudios.cameraview.CameraOptions;
import com.otaliastudios.cameraview.CameraView;
import com.otaliastudios.cameraview.controls.Facing;
import com.otaliastudios.cameraview.controls.Flash;
import com.otaliastudios.cameraview.frame.Frame;
import com.otaliastudios.cameraview.frame.FrameProcessor;
import com.otaliastudios.cameraview.size.Size;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import android.text.TextWatcher;
import android.text.Editable;

public class CameraOrboActivity extends AppCompatActivity {
    CameraView cameraView;
    RelativeLayout boundingBoxView;
    View afterCapturePreviewContainer;
    ImageView afterCaptureImageView;
    ImageView afterCaptureOverlayView;
    ImageView camera_overlay;
    ImageView btn_capture;
    TextView btn_autoCapture;
    TextView status;
    TextView done_btn;

    // Detection variables
    public Boolean takePhotoFlag = false;
    public Boolean QUEUE_CALCULATED = false;
    Bitmap capturedBitmap;
    public int QUEUE_SIZE = 2;
    LimitedArrayDeque<Box> limitedQueue;
    int realH = 0;
    int realW = 0;
    private final double threshold = 0.4D;
    private final double nms_threshold = 0.6D;
    //    public OrboList orboList = new OrboList();
    public OcrEngine ocrEngine;
    boolean isSquare = false;
    boolean isAutoCaptureOn = true;
    boolean isCapturePreviewOn = false;
    boolean cameraOpened = false;
    boolean currentMedicinePhotoTaken = false;
    boolean currentBarcodePhotoTaken = false;
    private float baseZoom = 0.0f;
    private final float zoomlevel = 0.09f;
    public int BARCODE_QUEUE_SIZE = 4;
    LimitedArrayDeque<List<Barcode>> limitedBarcodeDeque;
    Set<String> currentBarcodes = new HashSet<>();
    BarcodeScanner scanner;
    private boolean isProcessing = false;
    private final ExecutorService executor = Executors.newFixedThreadPool(2);
    private final ExecutorService barcodeExecutor = Executors.newSingleThreadExecutor();

    private int frameCounter = 0;

    private RadioGroup packageTypeGroup;

    private Boolean isPopupOpen = false;

    private String selectedPackageType = "Strip";
    private String updateQuantityEnabled = "0";


    private String scannedStatus = "";

    private boolean isStripSelected() {
        return "Strip".equals(selectedPackageType);
    }

    private boolean isUpdateQuantityEnabled() {
        return updateQuantityEnabled.equals("1");
    }

    private boolean isUpdating = false;

    private final List<CapturedResult> capturedResults = new ArrayList<>();

    public static CameraOrboActivity currentInstance;

    private BottomSheetDialog bottomSheetDialog;

    private boolean isBarcodeEnabled = true;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_camera_orbo);
        OrboDet.init(this.getAssets(), false);
        ocrEngine = new OcrEngine(this.getApplicationContext());
        setBarcodeScanner();
        setViews();
        setListeners();
        setCameraAndZoom();
        btn_capture.setClickable(false);
        btn_capture.setAlpha(0.5f);

        File captureDir = new File(getCacheDir(), "captures");
        if (!captureDir.exists()) {
            captureDir.mkdirs();
            Log.d("CameraOrboActivity", "Created capture directory: " + captureDir.getAbsolutePath());
        }

        String persistedType = loadSelectedPackageType();
        updateQuantityEnabled = loadSavedUpdateQuantityEnabled();
        isBarcodeEnabled = getBarcodeEnabled();
        if (persistedType != null) {
            selectedPackageType = persistedType;
            updatePackageTypeUI(persistedType);
            Log.d("CameraOrbo", "Restored persisted package type: " + persistedType);
        }

        if (updateQuantityEnabled != null) {
            Log.d("CameraOrbo", "Restored persisted updateQuantityEnabled: " + updateQuantityEnabled);
        }

        ImageView barcodeBtn = findViewById(R.id.barcode_off);
        barcodeBtn.setOnClickListener(v -> toggleBarcode(barcodeBtn));

        if (isBarcodeEnabled) {
            barcodeBtn.setImageResource(R.drawable.barcode_icon);
        } else {
            barcodeBtn.setImageResource(R.drawable.barcode_off_icon);
        }

        currentInstance = this;
        limitedQueue = new LimitedArrayDeque<>(10);
        limitedBarcodeDeque = new LimitedArrayDeque<>(8);
    }

    private void setBarcodeScanner() {
        BarcodeScannerOptions options = new BarcodeScannerOptions.Builder().setBarcodeFormats(Barcode.FORMAT_CODE_128, Barcode.FORMAT_EAN_8, Barcode.FORMAT_EAN_13, Barcode.FORMAT_UPC_A, Barcode.FORMAT_UPC_E, Barcode.FORMAT_QR_CODE).build();
        scanner = BarcodeScanning.getClient(options);
    }

    private void toggleBarcode(ImageView btn) {
        isBarcodeEnabled = !isBarcodeEnabled;
        saveBarcodeEnabled();
        if (isBarcodeEnabled) {
            btn.setImageResource(R.drawable.barcode_icon);
            Toast.makeText(this, "Barcode Scanner Enabled", Toast.LENGTH_SHORT).show();
        } else {
            btn.setImageResource(R.drawable.barcode_off_icon);
            Toast.makeText(this, "Barcode Scanner Disabled", Toast.LENGTH_SHORT).show();
        }
    }

    private void setViews() {
        this.status = findViewById(R.id.status);
        this.afterCapturePreviewContainer = findViewById(R.id.after_capture_preview_container);
        this.afterCapturePreviewContainer.setVisibility(View.GONE);
        this.afterCaptureImageView = findViewById(R.id.after_capture_imageview);
        this.afterCaptureOverlayView = findViewById(R.id.after_capture_overlayview);
        this.camera_overlay = findViewById(R.id.camera_overlay);
        this.cameraView = findViewById(R.id.camera);
        this.btn_capture = findViewById(R.id.btn_capture);
        this.boundingBoxView = findViewById(R.id.bounding_box_view);
        this.btn_autoCapture = findViewById(R.id.auto_capture);
        this.done_btn = findViewById(R.id.done);
        packageTypeGroup = findViewById(R.id.packageTypeGroup);
    }

    private void setListeners() {
        this.btn_autoCapture.setOnClickListener(v -> toggleAutoCapture());
        this.btn_capture.setOnClickListener(v -> {
            if (cameraOpened && !isCapturePreviewOn) {
                takePhotoFlag = true;
            }
        });

        done_btn.setOnClickListener(v -> {
            Intent resultIntent = new Intent();
            if (!capturedResults.isEmpty()) {
                CapturedResult lastResult = capturedResults.get(capturedResults.size() - 1);
                if (lastResult.result != null) {
                    resultIntent.putExtra("batch", lastResult.result.getBatch_no());
                    resultIntent.putExtra("mrp", lastResult.result.getMrp());
                    resultIntent.putExtra("expiry", lastResult.result.getExp_date());
                    resultIntent.putExtra("mfg", lastResult.result.getMfg_date());
                    resultIntent.putExtra("package_type", selectedPackageType);
                    resultIntent.putExtra("scan_status", scannedStatus);
                }

                resultIntent.putExtra("imagePath", lastResult.bitmapPath);

                if (lastResult.barcodes != null && lastResult.barcodes.length > 0) {
                    resultIntent.putExtra("barcodes", String.join(",", lastResult.barcodes));
                }
            } else {
                resultIntent.putExtra("batch", "");
                resultIntent.putExtra("mrp", "");
                resultIntent.putExtra("expiry", "");
                resultIntent.putExtra("mfg", "");
                resultIntent.putExtra("package_type", selectedPackageType);
                resultIntent.putExtra("scan_status", scannedStatus);
                resultIntent.putExtra("imagePath", "");
                resultIntent.putExtra("barcodes", "");
            }

            setResult(RESULT_OK, resultIntent);
            finish();
        });

        packageTypeGroup.setOnCheckedChangeListener((group, checkedId) -> {
            if (checkedId == R.id.rb_shipper) {
                selectedPackageType = "Shipper";
            } else if (checkedId == R.id.rb_box) {
                selectedPackageType = "Box";
            } else if (checkedId == R.id.rb_strip) {
                selectedPackageType = "Strip";
            }
            saveSelectedPackageType(selectedPackageType);
        });

    }

    private void setCameraAndZoom() {
        findViewById(R.id.zoomout).setOnClickListener(v -> doMainZoomOut(getCurrentZoom()));
        findViewById(R.id.zoominn).setOnClickListener(v -> doMainZoomIn(getCurrentZoom()));
        cameraView.setFacing(Facing.BACK);
        cameraView.setFlash(Flash.OFF);
        cameraView.setAutoFocusResetDelay(10L);
        cameraView.setUseDeviceOrientation(false);
        cameraView.setPlaySounds(true);
        cameraView.setLifecycleOwner(this);
        cameraView.addFrameProcessor(new FrameProcessor() {
            @SuppressLint("WrongThread")
            public void process(@NonNull Frame frame) {

                if (isPopupOpen) {
                    Log.d("CameraOrboActivity", "Returned due to opened pop up");
                    return;
                }

                if (isCapturePreviewOn) {
                    if (limitedQueue.getSize() > 0) {
                        limitedQueue.removeAll();
                    }
                    return;
                }
                byte[] data = frame.getData();
                Size size = frame.getSize();
                int rotation = frame.getRotation();
                int format = frame.getFormat();
                if (takePhotoFlag) {
                    takePhoto(data, size, rotation, format);
                    takePhotoFlag = false;
                } else if (!isProcessing) {
                    isProcessing = true;
                    processLiveFrameRaw(data, size, rotation, format);
                }
            }
        });
        cameraView.addCameraListener(new CameraListener() {
            public void onCameraOpened(@NonNull CameraOptions options) {
                super.onCameraOpened(options);
                makeSquare();
                new Handler().postDelayed(() -> {
                    cameraOpened = true;
                    btn_capture.setClickable(true);
                    btn_capture.setAlpha(1.0f);
                }, 80L);
            }
        });
    }

    void takePhoto(byte[] data, Size size, int rotation, int format) {
        YuvImage yuvImage = new YuvImage(data, format, size.getWidth(), size.getHeight(), null);
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        yuvImage.compressToJpeg(new Rect(0, 0, size.getWidth(), size.getHeight()), 95, out);
        byte[] jpegBytes = out.toByteArray();

        String path = saveJpegBytesToFile(jpegBytes);
        if (path != null) {
            showPreviewCaptureRaw(data, size, rotation, format, true, false, null);
        }
    }

    void processLiveFrameRaw(byte[] data, Size size, int rotation, int format) {
        realH = size.getWidth();
        realW = size.getHeight();
        new DetectMedicineBoxRawFrame(data, size, rotation, format, isSquare, new CountDownLatch(1)).executeOnExecutor(executor);
    }

    private void getBarcodeFromFrame(byte[] data, int width, int height, int rotation, final BarcodeCallback callback) {
        int captureNumber = capturedResults.size() + 1;

        InputImage image;
        try {
            image = InputImage.fromByteArray(data, width, height, rotation, InputImage.IMAGE_FORMAT_NV21);
        } catch (IllegalArgumentException e) {
            Log.e("CameraOrboActivity", "Failed to create InputImage for barcode, capture #" + captureNumber, e);
            runOnUiThread(() -> callback.onResult(new ArrayList<>()));
            return;
        }

        barcodeExecutor.execute(() -> {
            scanner.process(image).addOnSuccessListener(barcodes -> {
                runOnUiThread(() -> callback.onResult(barcodes));
            }).addOnFailureListener(e -> {
                Log.e("CameraOrboActivity", "Barcode scanning failed, capture #" + captureNumber, e);
                runOnUiThread(() -> callback.onResult(new ArrayList<>()));
            });
        });
    }

    interface BarcodeCallback {
        void onResult(List<Barcode> barcodes);
    }

    void makeSquare() {
        LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) boundingBoxView.getLayoutParams();
        layoutParams.height = boundingBoxView.getWidth();
        boundingBoxView.setLayoutParams(layoutParams);
        isSquare = true;
    }

    void toggleAutoCapture() {
        isAutoCaptureOn = !isAutoCaptureOn;
        btn_autoCapture.setText(isAutoCaptureOn ? "Auto📷 : ON" : "Auto📷 : OFF");
    }

    private float getCurrentZoom() {
        return cameraView.getZoom();
    }

    private void setzoom(float z) {
        cameraView.setZoom(z);
    }

    private void doZoomIn(float currentZoom) {
        if (currentZoom < 1.0 && getCurrentZoom() <= zoomlevel) {
            cameraView.setZoom(currentZoom + 0.1f);
        }
    }

    private void doMainZoomIn(float currentZoom) {
        if (currentZoom < 1.0 && getCurrentZoom() <= zoomlevel) {
            baseZoom = currentZoom + 0.03f;
            cameraView.setZoom(baseZoom);
        }
    }

    private String saveJpegBytesToFile(byte[] jpeg) {
        File dir = new File(getCacheDir(), "captures");
        File file = new File(dir, "capture_" + UUID.randomUUID() + ".jpg");
        try (FileOutputStream fos = new FileOutputStream(file)) {
            fos.write(jpeg);
            return file.getAbsolutePath();
        } catch (IOException e) {
            Log.e("CameraOrboActivity", "Save failed", e);
            return null;
        }
    }

    private void doMainZoomOut(float currentZoom) {
        if (currentZoom > 0) {
            baseZoom = currentZoom - 0.1f;
            cameraView.setZoom(baseZoom);
        }
    }

    private String saveBitmapToFile(Bitmap bitmap, int captureNumber) {
        if (bitmap == null) {
            Log.e("CameraOrboActivity", "Bitmap is null in saveBitmapToFile, capture #" + captureNumber);
            return null;
        }
        File captureDir = new File(getCacheDir(), "captures");
        File file = new File(captureDir, "capture_" + UUID.randomUUID().toString() + ".jpg");
        try (FileOutputStream out = new FileOutputStream(file)) {
            bitmap.compress(Bitmap.CompressFormat.JPEG, 80, out);
            out.flush();
            out.close();
            return file.getAbsolutePath();
        } catch (IOException e) {
            Log.e("CameraOrboActivity", "Error saving bitmap to file: " + file.getAbsolutePath() + ", capture #" + captureNumber, e);
            return null;
        }
    }

    private void showPreviewCaptureRaw(byte[] data, Size size, int rotation, int format, boolean autoCapture, boolean barCodeScanned, String[] barCodeValues) {
        isCapturePreviewOn = true;
        int captureNumber = capturedResults.size() + 1;
        Log.d("CameraOrboActivity", "Starting showPreviewCaptureRaw for capture #" + captureNumber);
        YuvImage yuvImage = new YuvImage(data, format, size.getWidth(), size.getHeight(), null);
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        yuvImage.compressToJpeg(new Rect(0, 0, size.getWidth(), size.getHeight()), 100, out);
        byte[] imageBytes = out.toByteArray();
        Bitmap image = BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.length);
        if (image == null) {
            Log.e("CameraOrboActivity", "Failed to decode YUV image in showPreviewCaptureRaw, capture #" + captureNumber);
            isCapturePreviewOn = false;
            return;
        }
        capturedBitmap = rotateBitmap(image, 90);
        if (capturedBitmap == null) {
            Log.e("CameraOrboActivity", "capturedBitmap is null after rotation, capture #" + captureNumber);
            isCapturePreviewOn = false;
            return;
        }
        Log.d("CameraOrboActivity", "capturedBitmap dimensions: " + capturedBitmap.getWidth() + "x" + capturedBitmap.getHeight() + ", capture #" + captureNumber);
        final Bitmap current = Bitmap.createBitmap(capturedBitmap);
        setzoom(baseZoom);
        if (barCodeScanned) {
            currentBarcodePhotoTaken = true;
            showCaptureAnimation(current, new Box[]{}, barCodeValues, captureNumber);
        } else {
            int startY = (current.getHeight() / 5) * 2;
            int endY = (current.getHeight() / 5) * 3;
            Box b = new Box(0f, startY, current.getWidth(), endY, 0, 0);
            final Box[] currentBoxesA = autoCapture ? OrboDet.detect(current, threshold, nms_threshold) : new Box[]{b};
            if (currentBoxesA.length == 0) {
                Log.d("CameraOrboActivity", "No boxes detected, skipping OCR, capture #" + captureNumber);
                isCapturePreviewOn = false;
                if (!current.isRecycled()) current.recycle();
                return;
            }
            currentMedicinePhotoTaken = true;
            Box centerBox = getCenterBox(currentBoxesA, current.getWidth(), current.getHeight());
            showCaptureAnimation(current, currentBoxesA, null, captureNumber);
            new Handler().postDelayed(() -> {
                if (currentBoxesA.length != 0) {
                    Bitmap croppedBitmap = getCroppedBitmapFromCurrentBox(current, capturedBitmap, autoCapture, centerBox);
                    if (croppedBitmap == null) {
                        Log.e("CameraOrboActivity", "croppedBitmap is null, capture #" + captureNumber);
                        isCapturePreviewOn = false;
                        if (!current.isRecycled()) current.recycle();
                        return;
                    }
                    Log.d("CameraOrboActivity", "croppedBitmap dimensions: " + croppedBitmap.getWidth() + "x" + croppedBitmap.getHeight() + ", capture #" + captureNumber);
                    if (!executor.isShutdown()) {
                        executor.execute(() -> {
                            OfflineResult offlineResult = null;
                            try {
                                offlineResult = ocrEngine.detectFromBitmapOCR(croppedBitmap, currentBoxesA[0].getLabel());
                            } catch (JSONException e) {
                                Log.e("CameraOrboActivity", "OCR returned empty or invalid JSON", e);
                                offlineResult = null;
                            }
                            String path = saveBitmapToFile(current, captureNumber);
                            OfflineResult finalOfflineResult = offlineResult;
                            runOnUiThread(() -> {
                                CapturedResult cr = new CapturedResult();
                                cr.bitmapPath = path;
                                cr.result = finalOfflineResult != null ? new ResultData(finalOfflineResult) : null;
                                cr.barcodes = barCodeValues;
                                capturedResults.add(cr);
                                if (finalOfflineResult == null) {
                                    showEmptyResultDialog(null, path, barCodeValues);
                                } else {
                                    String batch = finalOfflineResult.getBatch_no();
                                    if (batch == null || batch.trim().isEmpty()) {
                                        showEmptyResultDialog(finalOfflineResult, path, barCodeValues);
                                    } else {
                                        sendResultToFlutter(finalOfflineResult, path, barCodeValues);
                                    }
                                }

                                isCapturePreviewOn = false;
                                currentMedicinePhotoTaken = false;
                            });
                            croppedBitmap.recycle();
                        });
                    }
                } else {
                    Log.d("CameraOrboActivity", "croppedBitmap dimensions: fall back no boxes, capture #" + captureNumber);
                }
            }, 650);
        }
    }

    private void showCaptureAnimation(Bitmap current, Box[] boxes, String[] barcodes, int captureNumber) {
        Bitmap differenceBitmap = Bitmap.createBitmap(current.getWidth(), current.getHeight(), Bitmap.Config.ARGB_8888);
        if (boxes.length > 0) {
            drawBoxRects(differenceBitmap, boxes, false, realH, realW);
        }
        Glide.with(this).load(current).diskCacheStrategy(DiskCacheStrategy.NONE).skipMemoryCache(true).into(afterCaptureImageView);
        Glide.with(this).load(differenceBitmap).diskCacheStrategy(DiskCacheStrategy.NONE).skipMemoryCache(true).into(afterCaptureOverlayView);
        afterCapturePreviewContainer.setVisibility(View.VISIBLE);
        afterCapturePreviewContainer.setAlpha(0f);
        afterCapturePreviewContainer.animate().alpha(1f).setDuration(100).start();
        new Handler().postDelayed(this::ClickSound, 0);
        new Handler().postDelayed(() -> {
            afterCapturePreviewContainer.animate().translationY(900f).translationX(-300f).alpha(0f).scaleX(0.8f).scaleY(0.8f).setDuration(500).withEndAction(() -> {
                afterCapturePreviewContainer.setTranslationY(0f);
                afterCapturePreviewContainer.setTranslationX(0f);
                afterCapturePreviewContainer.setScaleX(1f);
                afterCapturePreviewContainer.setScaleY(1f);
                afterCapturePreviewContainer.setVisibility(View.GONE);
                new Handler().postDelayed(() -> isCapturePreviewOn = false, 400);
            }).start();
        }, 150);
        Log.d("CameraOrboActivity", "Displayed capture animation for capture #" + captureNumber);
    }

    private void ClickSound() {
        final MediaPlayer ring = MediaPlayer.create(this, R.raw.click);
        ring.start();
        new Handler().postDelayed(() -> {
            ring.stop();
            ring.release();
        }, 10 * 1000);
    }

    class DetectOCRFromBitmapImageFile extends AsyncTask<Void, Void, OfflineResult> {
        Bitmap croppeditmap;
        Bitmap fullBitmap;
        Box[] currentBoxesA;
        boolean onlyBarCode1;
        String[] barCodeValues;
        int captureNumber;

        public DetectOCRFromBitmapImageFile(Bitmap croppeditmap, Bitmap fullBitmap, Box[] currentBoxesA, boolean onlyBarCode, String[] barCodeValues, int captureNumber) {
            this.croppeditmap = croppeditmap;
            this.fullBitmap = fullBitmap;
            this.currentBoxesA = currentBoxesA;
            this.onlyBarCode1 = onlyBarCode;
            this.barCodeValues = barCodeValues;
            this.captureNumber = captureNumber;
        }

        @Override
        protected OfflineResult doInBackground(Void... voids) {
            if (onlyBarCode1) {
                return null;
            } else {
                try {
                    return ocrEngine.detectFromBitmapOCR(croppeditmap, currentBoxesA[0].getLabel());
                } catch (Exception e) {
                    Log.e("CameraOrboActivity", "OCR processing failed, capture #" + captureNumber, e);
                    return null;
                }
            }
        }

        protected void onPostExecute(OfflineResult offlineResult) {
            if (isPopupOpen) {
                isProcessing = false;
                Log.d("CameraOrboActivity", "Returned due to opened pop up");
                return;
            }

            String bitmapPath = saveBitmapToFile(fullBitmap, captureNumber);
            if (bitmapPath == null) {
                Toast.makeText(CameraOrboActivity.this, "Failed to save image for capture #" + captureNumber, Toast.LENGTH_SHORT).show();
                isCapturePreviewOn = false;
                if (!croppeditmap.isRecycled()) croppeditmap.recycle();
                if (!fullBitmap.isRecycled()) fullBitmap.recycle();
                return;
            }

            CapturedResult capturedResult = new CapturedResult();
            capturedResult.bitmapPath = bitmapPath;
            capturedResult.result = offlineResult != null ? new ResultData(offlineResult) : null;
            capturedResult.barcodes = onlyBarCode1 ? barCodeValues : currentBarcodes.toArray(new String[0]);
            capturedResults.add(capturedResult);
            Log.d("CameraOrboActivity", "Stored CapturedResult for capture #" + captureNumber + ", bitmapPath: " + bitmapPath);

            for (int i = 0; i < capturedResults.size(); i++) {
                File file = new File(capturedResults.get(i).bitmapPath);
                Log.d("CameraOrboActivity", "After capture #" + captureNumber + ", Result #" + (i + 1) + " bitmapPath: " + capturedResults.get(i).bitmapPath + ", exists: " + file.exists() + ", size: " + (file.exists() ? file.length() : 0) + " bytes");
            }

            if (!croppeditmap.isRecycled()) croppeditmap.recycle();
            if (!fullBitmap.isRecycled()) fullBitmap.recycle();

            if (offlineResult == null) {
                showEmptyResultDialog(null, bitmapPath, barCodeValues);
            } else {
                String batch = offlineResult.getBatch_no();
                if (batch == null || batch.trim().isEmpty()) {
                    showEmptyResultDialog(offlineResult, bitmapPath, capturedResult.barcodes);
                } else {
                    sendResultToFlutter(offlineResult, bitmapPath, capturedResult.barcodes);
                }
            }

            isCapturePreviewOn = false;
        }
    }

    class DetectMedicineBoxRawFrame extends AsyncTask<Void, Void, MedBarResult> {
        private byte[] data;
        private Size size;
        private int rotation;
        private int format;
        boolean isSquare;
        CountDownLatch latch;
        long start1;

        public DetectMedicineBoxRawFrame(byte[] data, Size size, int rotation, int format, boolean isSquare, CountDownLatch latch) {
            this.data = data;
            this.size = size;
            this.rotation = rotation;
            this.format = format;
            this.isSquare = isSquare;
            this.latch = latch;
        }

        @Override
        protected MedBarResult doInBackground(Void... voids) {
            final List<Barcode>[] barcodes = new List[]{new ArrayList<>()};
            if (isBarcodeEnabled && !currentBarcodePhotoTaken) {
                getBarcodeFromFrame(data, size.getWidth(), size.getHeight(), rotation, result -> barcodes[0] = result);
                try {
                    Thread.sleep(50);
                } catch (InterruptedException e) {
                    Log.e("CameraOrboActivity", "Interrupted Thread.sleep", e);
                }
            } else {
                barcodes[0] = new ArrayList<>();
            }

//            if (!currentBarcodePhotoTaken) {
//                getBarcodeFromFrame(data, size.getWidth(), size.getHeight(), rotation, result -> barcodes[0] = result);
//                try {
//                    Thread.sleep(50);
//                } catch (InterruptedException e) {
//                    Log.e("CameraOrboActivity", "Interrupted Thread.sleep", e);
//                }
//            }
            if (!takePhotoFlag) {
                start1 = System.currentTimeMillis();
                return new MedBarResult(OrboDet.detectRaw(data, size.getWidth(), size.getHeight(), threshold, nms_threshold), barcodes[0]);
            } else {
                int startY = (size.getWidth() / 5) * 2;
                int endY = (size.getHeight() / 5) * 3;
                Box b = new Box(0f, startY, size.getHeight(), endY, 0, 0);
                return new MedBarResult(new Box[]{b}, barcodes[0]);
            }
        }

        protected void onPostExecute(MedBarResult medBarResult) {
            if (isDestroyed()) {
                isProcessing = false;
                latch.countDown();
                return;
            }
            long star2 = System.currentTimeMillis();
            if (!QUEUE_CALCULATED) {
                QUEUE_CALCULATED = true;
                long ft = star2 - start1;
                if (ft > 150) QUEUE_SIZE = 2;
                else if (ft > 120) QUEUE_SIZE = 3;
                else if (ft > 75) QUEUE_SIZE = 4;
                else QUEUE_SIZE = 5;
                QUEUE_SIZE = QUEUE_SIZE + 1;
                BARCODE_QUEUE_SIZE = QUEUE_SIZE + 2;
                limitedBarcodeDeque = new LimitedArrayDeque<>(BARCODE_QUEUE_SIZE);
                limitedQueue = new LimitedArrayDeque<>(QUEUE_SIZE);
            }
            if (medBarResult.getBarcodes() != null && !medBarResult.getBarcodes().isEmpty()) {
                limitedBarcodeDeque.add(medBarResult.getBarcodes());
                for (Barcode barcode : medBarResult.getBarcodes()) {
                    if (barcode.getRawValue() != null) {
                        currentBarcodes.add(barcode.getRawValue());
                    }
                }
            } else {
                currentBarcodePhotoTaken = false;
                if (limitedBarcodeDeque.getSize() > 0) {
                    limitedBarcodeDeque.removeAll();
                }
            }
            if (limitedBarcodeDeque.getSize() >= BARCODE_QUEUE_SIZE && !currentBarcodePhotoTaken) {
                List<Barcode> lastBarcodes = limitedBarcodeDeque.getLastElement();
                String[] barCodeValues = new String[lastBarcodes.size()];
                for (int i = 0; i < lastBarcodes.size(); i++) {
                    barCodeValues[i] = lastBarcodes.get(i).getRawValue();
                }
                showPreviewCaptureRaw(data, size, rotation, format, false, true, barCodeValues);
                if (limitedBarcodeDeque.getSize() > 0) {
                    limitedBarcodeDeque.removeAll();
                }
            } else {
                if (takePhotoFlag) {
                    takePhotoFlag = false;
                    showPreviewCaptureRaw(data, size, rotation, format, false, false, null);
                } else {
                    if (realH != 0) {
                        Bitmap differenceBitmap = Bitmap.createBitmap(size.getHeight(), realH, Bitmap.Config.ARGB_8888);
                        drawBoxRects(differenceBitmap, medBarResult.getBoxes(), true, realH, realW);
                        Glide.with(CameraOrboActivity.this).load(differenceBitmap).into(camera_overlay);
                        if (medBarResult.getBoxes().length != 0) {
                            limitedQueue.add(getCenterBox(medBarResult.getBoxes(), realH, realH));
                            if (limitedQueue.getSize() == QUEUE_SIZE) {
                                float x0dif = Math.abs(limitedQueue.getFirstElement().x0 - limitedQueue.getLastElement().x0);
                                float y0dif = Math.abs(limitedQueue.getFirstElement().y0 - limitedQueue.getLastElement().y0);
                                if (isAutoCaptureOn) {
                                    if (x0dif < 10 && y0dif < 10) {
                                        if (currentMedicinePhotoTaken) {
                                            status.setText("Please change the medicine");
                                        } else {
                                            status.setText("Focus Inside");
                                            float boxWidth = limitedQueue.getLastElement().x1 - limitedQueue.getLastElement().x0;
                                            if (boxWidth < 80) {
                                                doZoomIn(getCurrentZoom());
                                                if (limitedQueue.getSize() > 0) {
                                                    limitedQueue.removeAll();
                                                }
                                            } else {
                                                showPreviewCaptureRaw(data, size, rotation, format, true, false, null);
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            setzoom(baseZoom);
                            currentMedicinePhotoTaken = false;
                        }
                    } else {
                        currentMedicinePhotoTaken = false;
                    }
                }
            }
            isProcessing = false;
            latch.countDown();
        }
    }

    @Override
    public void onDestroy() {
        super.onDestroy();
        executor.shutdown();
        barcodeExecutor.shutdown();
        if (currentInstance == this) {
            currentInstance = null;
        }
        Log.d("CameraOrboActivity", "onDestroy: Files will be cleaned up in ResultsActivity");
    }

    public static boolean handleFlutterProductSheet(String productJsonString) {
        if (currentInstance != null) {
            currentInstance.runOnUiThread(() -> {
                try {
                    JSONObject productJson = new JSONObject(productJsonString);
                    currentInstance.showProductDetailSheet(productJson);
                } catch (Exception e) {
                    Log.e("CameraOrboActivity", "Failed to show product sheet from Flutter (Static Call)", e);
                }
            });
            return true;
        }
        return false;
    }

    private void sendResultToFlutter(OfflineResult offlineResult, String bitmapPath, String[] barcodes) {
        runOnUiThread(() -> {
            if (MainActivity.getMethodChannel() != null) {
                Map<String, Object> resultMap = new HashMap<>();
                if (offlineResult != null) {
                    if (offlineResult.getBatch_no().isEmpty()) {
                        Toast.makeText(CameraOrboActivity.this, "Invalid Batch Number Re-Scan", Toast.LENGTH_SHORT).show();
                    } else {
//                        Toast.makeText(CameraOrboActivity.this, "Please wait verifying results...", Toast.LENGTH_SHORT).show();
                    }
                    resultMap.put("batch", offlineResult.getBatch_no());
                    resultMap.put("mrp", offlineResult.getMrp());
                    resultMap.put("expiry", offlineResult.getExp_date());
                    resultMap.put("mfg", offlineResult.getMfg_date());
                    resultMap.put("scan_status", scannedStatus);
                }
                resultMap.put("package_type", selectedPackageType);
                resultMap.put("imagePath", bitmapPath);
                if (barcodes != null) {
                    resultMap.put("barcodes", Arrays.asList(barcodes));
                } else {
                    resultMap.put("barcodes", new ArrayList<String>());
                }

                MainActivity.getMethodChannel().invokeMethod("onCaptureResult", resultMap);
            }
        });
    }

    @SuppressLint("SetTextI18n")
    private void showProductDetailSheet(JSONObject productJson) {
        Log.d("AllScan", "showProductDetailSheet() called");

        scannedStatus = productJson.optString("scan_status", "");

        Log.d("AllScan", "showProductDetailSheet() -> scannedStatus: " + scannedStatus);

        /// Based on fuzzy_added, set package type selection
        int fuzzyAdded = productJson.optInt("fuzzy_added", 0);
        if (fuzzyAdded == 1) {
            packageTypeGroup = findViewById(R.id.packageTypeGroup);
            selectedPackageType = productJson.optString("package_type", "Strip");
            if (packageTypeGroup != null) {
                switch (selectedPackageType) {
                    case "Strip":
                        packageTypeGroup.check(R.id.rb_strip);
                        break;
                    case "Box":
                        packageTypeGroup.check(R.id.rb_box);
                        break;
                    case "Shipper":
                        packageTypeGroup.check(R.id.rb_shipper);
                        break;
                }
            }
        }

        Product product = new Product(productJson);

        if (!isStripSelected()) {
            if (product.getBoxUom() == 0 && selectedPackageType.equals("Box")) {
                Log.d("AllScan", "Missing UOM values — prompting user...");
                showUomInputPopup(product);
                return;
            }
            if (product.getShipperUom() == 0 && selectedPackageType.equals("Shipper")) {
                Log.d("AllScan", "Missing UOM values — prompting user...");
                showUomInputPopup(product);
                return;
            }
        }

        /// ----------------------------------------------------
        /// 1️⃣ Auto-increment logic based on selected type
        /// ----------------------------------------------------
        int initialQuantity = product.getScannedQty();

        switch (selectedPackageType) {
            case "Strip":
                initialQuantity += 1;
                break;
            case "Box":
                initialQuantity += product.getBoxUom();
                break;
            case "Shipper":
                initialQuantity += product.getShipperUom();
                break;
        }

        product.setScannedQty(initialQuantity);
        Log.d("AllScan", "Auto incremented scannedQty to: " + initialQuantity);

        try {
            if (bottomSheetDialog != null && bottomSheetDialog.isShowing()) {
                bottomSheetDialog.dismiss();
            }

            bottomSheetDialog = new BottomSheetDialog(this);
            View sheetView = getLayoutInflater().inflate(R.layout.product_detail_sheet, null);

            TextView name = sheetView.findViewById(R.id.product_name);
            TextView batch = sheetView.findViewById(R.id.product_batch);
            TextView mrpTv = sheetView.findViewById(R.id.product_mrp);
            TextView product_actual_qty = sheetView.findViewById(R.id.product_actual_qty);
            EditText quantityEt = sheetView.findViewById(R.id.product_quantity);
            Button btnMinus = sheetView.findViewById(R.id.btn_minus);
            Button btnPlus = sheetView.findViewById(R.id.btn_plus);

            /// Box-related
            LinearLayout boxQtyLayout = sheetView.findViewById(R.id.box_qty_layout);
            EditText boxQuantityEt = sheetView.findViewById(R.id.box_product_quantity);
            Button boxBtnMinus = sheetView.findViewById(R.id.box_btn_minus);
            Button boxBtnPlus = sheetView.findViewById(R.id.box_btn_plus);

            /// Shipper-related
            LinearLayout shipperQtyLayout = sheetView.findViewById(R.id.shipper_qty_layout);
            EditText shipperQuantityEt = sheetView.findViewById(R.id.shipper_product_quantity);
            Button shipperBtnMinus = sheetView.findViewById(R.id.shipper_btn_minus);
            Button shipperBtnPlus = sheetView.findViewById(R.id.shipper_btn_plus);

            TextView totalQtyTv = sheetView.findViewById(R.id.total_quantity_tv);

            int boxUom = product.getBoxUom();
            int shipperUom = product.getShipperUom();

            /// ----------------------------------------------------
            /// 2️⃣ Initialize UI fields
            /// ----------------------------------------------------
            name.setText(product.getProductName().isEmpty() ? "-" : product.getProductName());
            batch.setText("Batch: " + (product.getBatchNumber().isEmpty() ? "-" : product.getBatchNumber()));
            mrpTv.setText("MRP: " + (product.getMrp() == 0.0 ? "-" : String.valueOf(product.getMrp())));
            product_actual_qty.setText("Actual Qty: " + (product.getActualQty() == 0 ? "-" : product.getActualQty()));

            initializeQuantities(product, quantityEt, boxQuantityEt, shipperQuantityEt, totalQtyTv);

            /// Show only relevant layout
            if (Objects.equals(selectedPackageType, "Box")) {
                boxQtyLayout.setVisibility(View.VISIBLE);
                shipperQtyLayout.setVisibility(View.GONE);
            } else if (Objects.equals(selectedPackageType, "Shipper")) {
                shipperQtyLayout.setVisibility(View.VISIBLE);
                boxQtyLayout.setVisibility(View.GONE);
            } else {
                boxQtyLayout.setVisibility(View.GONE);
                shipperQtyLayout.setVisibility(View.GONE);
            }

            /// ----------------------------------------------------
            /// 3️⃣ Compute base quantity
            /// ----------------------------------------------------
            int scannedQty = product.getScannedQty();
            int currentBoxCount = (boxUom > 0) ? scannedQty / boxUom : 0;
            int currentShipperCount = (shipperUom > 0) ? scannedQty / shipperUom : 0;

            int baseQty;
            if (Objects.equals(selectedPackageType, "Box")) {
                baseQty = scannedQty - (currentBoxCount * boxUom);
                boxQuantityEt.setText(String.valueOf(currentBoxCount));
            } else if (Objects.equals(selectedPackageType, "Shipper")) {
                baseQty = scannedQty - (currentShipperCount * shipperUom);
                shipperQuantityEt.setText(String.valueOf(currentShipperCount));
            } else {
                baseQty = scannedQty;
            }

            final int boxUomFinal = boxUom;
            final int shipperUomFinal = shipperUom;
            final int[] boxCount = {currentBoxCount};
            final int[] shipperCount = {currentShipperCount};

            quantityEt.setText(String.valueOf(scannedQty));
            totalQtyTv.setText("Total Qty: " + scannedQty);

            /// --------------------------------------------------------
            ///  Button Visibility & Edit Logic
            /// --------------------------------------------------------
            boolean canUpdate = isUpdateQuantityEnabled();

            // Hide/Show all plus/minus buttons
            btnPlus.setVisibility(canUpdate ? View.VISIBLE : View.GONE);
            btnMinus.setVisibility(canUpdate ? View.VISIBLE : View.GONE);

            boxBtnPlus.setVisibility(canUpdate ? View.VISIBLE : View.GONE);
            boxBtnMinus.setVisibility(canUpdate ? View.VISIBLE : View.GONE);

            shipperBtnPlus.setVisibility(canUpdate ? View.VISIBLE : View.GONE);
            shipperBtnMinus.setVisibility(canUpdate ? View.VISIBLE : View.GONE);

            // Make EditTexts non-editable if disabled
            makeReadOnly(quantityEt, !canUpdate);
            makeReadOnly(boxQuantityEt, !canUpdate);
            makeReadOnly(shipperQuantityEt, !canUpdate);

            // Disable click listeners if user cannot update
            if (!canUpdate) {
                btnPlus.setOnClickListener(null);
                btnMinus.setOnClickListener(null);
                boxBtnPlus.setOnClickListener(null);
                boxBtnMinus.setOnClickListener(null);
                shipperBtnPlus.setOnClickListener(null);
                shipperBtnMinus.setOnClickListener(null);

                bottomSheetDialog.setContentView(sheetView);
                bottomSheetDialog.show();
                return;
            }

            /// -------------------------------------------------------
            ///  MANUAL EDIT LOGIC FOR BOX / SHIPPER / STRIP
            /// --------------------------------------------------------

            quantityEt.addTextChangedListener(new SimpleTextWatcher() {
                @Override
                public void onTextChanged(CharSequence s, int start, int before, int count) {
                    if (!canUpdate || isUpdating) return;

                    isUpdating = true;

                    int qty = safeParseInt(s.toString(), product.getScannedQty());
                    product.setScannedQty(qty);
                    totalQtyTv.setText("Total Qty: " + qty);

                    if (boxUomFinal > 0) {
                        int boxes = qty / boxUomFinal;
                        boxQuantityEt.setText(String.valueOf(boxes));
                        boxCount[0] = boxes;
                    }

                    if (shipperUomFinal > 0) {
                        int shippers = qty / shipperUomFinal;
                        shipperQuantityEt.setText(String.valueOf(shippers));
                        shipperCount[0] = shippers;
                    }

                    verify(product);
                    isUpdating = false;
                }
            });

            boxQuantityEt.addTextChangedListener(new SimpleTextWatcher() {
                @Override
                public void onTextChanged(CharSequence s, int start, int before, int count) {
                    if (!canUpdate || isUpdating) return;

                    isUpdating = true;

                    int boxes = safeParseInt(s.toString(), 0);
                    int previousBoxCount = boxCount[0];
                    boxCount[0] = boxes;

                    // Get current quantity and calculate the difference
                    int currentQty = safeParseInt(quantityEt.getText().toString(), product.getScannedQty());
                    int boxDifference = boxes - previousBoxCount;
                    int total = currentQty + (boxDifference * boxUomFinal);

                    if (total < 0) total = 0;

                    quantityEt.setText(String.valueOf(total));
                    totalQtyTv.setText("Total Qty: " + total);
                    product.setScannedQty(total);

                    if (shipperUomFinal > 0) {
                        int shippers = total / shipperUomFinal;
                        shipperQuantityEt.setText(String.valueOf(shippers));
                        shipperCount[0] = shippers;
                    }

                    verify(product);
                    isUpdating = false;
                }
            });

            shipperQuantityEt.addTextChangedListener(new SimpleTextWatcher() {
                @Override
                public void onTextChanged(CharSequence s, int start, int before, int count) {
                    if (!canUpdate || isUpdating) return;

                    isUpdating = true;

                    int shippers = safeParseInt(s.toString(), 0);
                    int previousShipperCount = shipperCount[0];
                    shipperCount[0] = shippers;

                    // Get current quantity and calculate the difference
                    int currentQty = safeParseInt(quantityEt.getText().toString(), product.getScannedQty());
                    int shipperDifference = shippers - previousShipperCount;
                    int total = currentQty + (shipperDifference * shipperUomFinal);

                    if (total < 0) total = 0;

                    quantityEt.setText(String.valueOf(total));
                    totalQtyTv.setText("Total Qty: " + total);
                    product.setScannedQty(total);

                    if (boxUomFinal > 0) {
                        int boxes = total / boxUomFinal;
                        boxQuantityEt.setText(String.valueOf(boxes));
                        boxCount[0] = boxes;
                    }

                    verify(product);
                    isUpdating = false;
                }
            });

            /// ----------------------------------------------------
            ///  Normal qty plus/minus logic (increments by 1)
            /// ----------------------------------------------------
            btnMinus.setOnClickListener(v -> {
                isUpdating = true;

                int qty = safeParseInt(quantityEt.getText().toString(), product.getScannedQty());
                if (qty > 1) {
                    qty--;
                    quantityEt.setText(String.valueOf(qty));
                    totalQtyTv.setText("Total Qty: " + qty);
                    product.setScannedQty(qty);

                    /// 🔹 Auto-update Box & Shipper counts
                    if (boxUomFinal > 0) {
                        int updatedBoxQty = qty / boxUomFinal;
                        boxQuantityEt.setText(String.valueOf(updatedBoxQty));
                        boxCount[0] = updatedBoxQty;
                    }
                    if (shipperUomFinal > 0) {
                        int updatedShipperQty = qty / shipperUomFinal;
                        shipperQuantityEt.setText(String.valueOf(updatedShipperQty));
                        shipperCount[0] = updatedShipperQty;
                    }

                    verify(product);
                }

                isUpdating = false;
            });

            btnPlus.setOnClickListener(v -> {
                isUpdating = true;

                int qty = safeParseInt(quantityEt.getText().toString(), product.getScannedQty());
                qty++;
                quantityEt.setText(String.valueOf(qty));
                totalQtyTv.setText("Total Qty: " + qty);
                product.setScannedQty(qty);

                /// 🔹 Auto-update Box & Shipper counts
                if (boxUomFinal > 0) {
                    int updatedBoxQty = qty / boxUomFinal;
                    boxQuantityEt.setText(String.valueOf(updatedBoxQty));
                    boxCount[0] = updatedBoxQty;
                }
                if (shipperUomFinal > 0) {
                    int updatedShipperQty = qty / shipperUomFinal;
                    shipperQuantityEt.setText(String.valueOf(updatedShipperQty));
                    shipperCount[0] = updatedShipperQty;
                }

                verify(product);

                isUpdating = false;
            });

            /// ----------------------------------------------------
            /// Box plus/minus logic (ADD/SUBTRACT boxUom to current qty)
            /// ----------------------------------------------------
            boxBtnMinus.setOnClickListener(v -> {
                isUpdating = true;

                int currentQty = safeParseInt(quantityEt.getText().toString(), product.getScannedQty());

                // Subtract boxUom from current quantity
                int newQty = currentQty - boxUomFinal;
                if (newQty < 0) newQty = 0;

                quantityEt.setText(String.valueOf(newQty));
                totalQtyTv.setText("Total Qty: " + newQty);
                product.setScannedQty(newQty);

                // Update box count based on new quantity
                if (boxUomFinal > 0) {
                    int updatedBoxQty = newQty / boxUomFinal;
                    boxQuantityEt.setText(String.valueOf(updatedBoxQty));
                    boxCount[0] = updatedBoxQty;
                }

                /// 🔹 Update shipper qty accordingly
                if (shipperUomFinal > 0) {
                    int updatedShipperQty = newQty / shipperUomFinal;
                    shipperQuantityEt.setText(String.valueOf(updatedShipperQty));
                    shipperCount[0] = updatedShipperQty;
                }

                verify(product);

                isUpdating = false;
            });

            boxBtnPlus.setOnClickListener(v -> {
                isUpdating = true;

                int currentQty = safeParseInt(quantityEt.getText().toString(), product.getScannedQty());

                // Add boxUom to current quantity
                int newQty = currentQty + boxUomFinal;

                quantityEt.setText(String.valueOf(newQty));
                totalQtyTv.setText("Total Qty: " + newQty);
                product.setScannedQty(newQty);

                // Update box count based on new quantity
                if (boxUomFinal > 0) {
                    int updatedBoxQty = newQty / boxUomFinal;
                    boxQuantityEt.setText(String.valueOf(updatedBoxQty));
                    boxCount[0] = updatedBoxQty;
                }

                /// 🔹 Update shipper qty accordingly
                if (shipperUomFinal > 0) {
                    int updatedShipperQty = newQty / shipperUomFinal;
                    shipperQuantityEt.setText(String.valueOf(updatedShipperQty));
                    shipperCount[0] = updatedShipperQty;
                }

                verify(product);

                isUpdating = false;
            });

            /// ----------------------------------------------------
            /// Shipper plus/minus logic (ADD/SUBTRACT shipperUom to current qty)
            /// ----------------------------------------------------
            shipperBtnMinus.setOnClickListener(v -> {
                isUpdating = true;

                int currentQty = safeParseInt(quantityEt.getText().toString(), product.getScannedQty());

                // Subtract shipperUom from current quantity
                int newQty = currentQty - shipperUomFinal;
                if (newQty < 0) newQty = 0;

                quantityEt.setText(String.valueOf(newQty));
                totalQtyTv.setText("Total Qty: " + newQty);
                product.setScannedQty(newQty);

                /// 🔹 Update box qty accordingly
                if (boxUomFinal > 0) {
                    int updatedBoxQty = newQty / boxUomFinal;
                    boxQuantityEt.setText(String.valueOf(updatedBoxQty));
                    boxCount[0] = updatedBoxQty;
                }

                // Update shipper count based on new quantity
                if (shipperUomFinal > 0) {
                    int updatedShipperQty = newQty / shipperUomFinal;
                    shipperQuantityEt.setText(String.valueOf(updatedShipperQty));
                    shipperCount[0] = updatedShipperQty;
                }

                verify(product);

                isUpdating = false;
            });

            shipperBtnPlus.setOnClickListener(v -> {
                isUpdating = true;

                int currentQty = safeParseInt(quantityEt.getText().toString(), product.getScannedQty());

                // Add shipperUom to current quantity
                int newQty = currentQty + shipperUomFinal;

                quantityEt.setText(String.valueOf(newQty));
                totalQtyTv.setText("Total Qty: " + newQty);
                product.setScannedQty(newQty);

                /// 🔹 Update box qty accordingly
                if (boxUomFinal > 0) {
                    int updatedBoxQty = newQty / boxUomFinal;
                    boxQuantityEt.setText(String.valueOf(updatedBoxQty));
                    boxCount[0] = updatedBoxQty;
                }

                // Update shipper count based on new quantity
                if (shipperUomFinal > 0) {
                    int updatedShipperQty = newQty / shipperUomFinal;
                    shipperQuantityEt.setText(String.valueOf(updatedShipperQty));
                    shipperCount[0] = updatedShipperQty;
                }

                verify(product);

                isUpdating = false;
            });

            bottomSheetDialog.setContentView(sheetView);
            if (bottomSheetDialog.getWindow() != null) {
                bottomSheetDialog.getWindow().setDimAmount(0f);
            }
            verify(product);
            bottomSheetDialog.show();

            Log.d("AllScan", "Bottom sheet shown successfully, qty=" + product.getScannedQty());

        } catch (Exception e) {
            Log.e("AllScan", "Error showing product detail sheet", e);
        }
    }

    abstract class SimpleTextWatcher implements TextWatcher {
        @Override
        public void beforeTextChanged(CharSequence s, int start, int count, int after) {
        }

        @Override
        public void afterTextChanged(Editable s) {
        }
    }

    private void makeReadOnly(EditText editText, boolean locked) {
        editText.setFocusable(!locked);
        editText.setFocusableInTouchMode(!locked);
        editText.setClickable(!locked);
    }

    private int safeParseInt(String s, int fallback) {
        try {
            return Integer.parseInt(s.trim());
        } catch (Exception e) {
            return fallback;
        }
    }

    private void initializeQuantities(Product product, EditText quantityEt, EditText boxQuantityEt, EditText shipperQuantityEt, TextView totalQtyTv) {

        int scannedQty = product.getScannedQty();
        int boxUom = product.getBoxUom();
        int shipperUom = product.getShipperUom();

        int boxQty = 0;
        int shipperQty = 0;

        if (boxUom > 0 && scannedQty >= boxUom) {
            boxQty = scannedQty / boxUom;
        }

        if (shipperUom > 0 && scannedQty >= shipperUom) {
            shipperQty = scannedQty / shipperUom;
        }

        // Update EditTexts
        boxQuantityEt.setText(String.valueOf(boxQty));
        shipperQuantityEt.setText(String.valueOf(shipperQty));
        quantityEt.setText(String.valueOf(scannedQty));

        // Update total qty label
        totalQtyTv.setText("Total Qty: " + scannedQty);
    }

    private void verify(Product product) {
        product.setScanStatus(scannedStatus);
        product.setPackageType(selectedPackageType);
        if (MainActivity.getMethodChannel() != null) {
            Map<String, Object> map = new HashMap<>();
            JSONObject json = product.toJson();
            Iterator<String> keys = json.keys();
            while (keys.hasNext()) {
                String key = keys.next();
                map.put(key, json.opt(key));
            }

            MainActivity.getMethodChannel().invokeMethod("onProductVerified", map);
            Log.d("AllScan", "Sent onProductVerified " + map);
        }
    }

    @SuppressLint("SetTextI18n")
    private void showUomInputPopup(Product product) {
        Dialog dialog = new Dialog(this);
        dialog.requestWindowFeature(Window.FEATURE_NO_TITLE);
        dialog.setContentView(R.layout.uom_input_sheet);
        isPopupOpen = true;
        Log.d("CameraOrboActivity", "Marked pop up -->" + isPopupOpen);
        Window window = dialog.getWindow();
        if (window != null) {
            window.setBackgroundDrawable(new ColorDrawable(Color.TRANSPARENT));
            window.setGravity(Gravity.CENTER);

            WindowManager.LayoutParams params = new WindowManager.LayoutParams();
            params.copyFrom(window.getAttributes());

            int marginInDp = 30;
            int marginInPx = (int) (marginInDp * getResources().getDisplayMetrics().density + 0.5f);

            int screenWidth = getResources().getDisplayMetrics().widthPixels;
            params.width = screenWidth - (marginInPx * 2);

            params.height = WindowManager.LayoutParams.WRAP_CONTENT;
            window.setAttributes(params);

            window.clearFlags(WindowManager.LayoutParams.FLAG_DIM_BEHIND);
            window.addFlags(WindowManager.LayoutParams.FLAG_DIM_BEHIND);
            window.setDimAmount(0.5f);

            window.setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_STATE_VISIBLE | WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE);
        }


        EditText boxEt = dialog.findViewById(R.id.box_uom_input);
        EditText shipperEt = dialog.findViewById(R.id.shipper_uom_input);
        TextView header = dialog.findViewById(R.id.uom_header);
        Button saveBtn = dialog.findViewById(R.id.save_uom_btn);
        View root = dialog.findViewById(R.id.uom_popup_root);

        /// Hide both inputs by default
        boxEt.setVisibility(View.GONE);
        shipperEt.setVisibility(View.GONE);

        /// Pre-fill existing values if > 0
        if (product.getBoxUom() > 0) boxEt.setText(String.valueOf(product.getBoxUom()));
        if (product.getShipperUom() > 0) shipperEt.setText(String.valueOf(product.getShipperUom()));

        /// Determine which input to show
        final EditText targetInput;
        if ("Box".equals(selectedPackageType)) {
            header.setText("Enter Box Quantity");
            boxEt.setVisibility(View.VISIBLE);
            targetInput = boxEt;
        } else {
            header.setText("Enter Shipper Quantity");
            shipperEt.setVisibility(View.VISIBLE);
            targetInput = shipperEt;
        }

        /// Autofocus and show keyboard safely
        targetInput.post(() -> {
            targetInput.requestFocus();
            InputMethodManager imm = (InputMethodManager) getSystemService(Context.INPUT_METHOD_SERVICE);
            if (imm != null) {
                imm.showSoftInput(targetInput, InputMethodManager.SHOW_IMPLICIT);
            }
        });

        Animation zoomIn = AnimationUtils.loadAnimation(this, R.anim.popup_zoom_in);
        Animation fadeIn = AnimationUtils.loadAnimation(this, R.anim.popup_fade_in);
        AnimationSet set = new AnimationSet(true);
        set.addAnimation(zoomIn);
        set.addAnimation(fadeIn);
        root.startAnimation(set);

        /// Save button click
        saveBtn.setOnClickListener(v -> {
            int boxValue = parseIntegerSafe(boxEt.getText().toString());
            int shipperValue = parseIntegerSafe(shipperEt.getText().toString());

            if ("Box".equals(selectedPackageType) && boxValue <= 0) {
                Toast.makeText(this, "Enter valid Box UOM", Toast.LENGTH_SHORT).show();
                return;
            }

            if ("Shipper".equals(selectedPackageType) && shipperValue <= 0) {
                Toast.makeText(this, "Enter valid Shipper UOM", Toast.LENGTH_SHORT).show();
                return;
            }

            product.setBoxUom(boxValue);
            product.setShipperUom(shipperValue);

            dialog.dismiss();

            verify(product);
            showProductDetailSheet(product.toJson());
        });

        dialog.setOnDismissListener(d -> {
            isPopupOpen = false;
            Log.d("CameraOrboActivity", "Marked pop up closed -->" + isPopupOpen);
        });

        dialog.show();
    }

    private int parseIntegerSafe(String value) {
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private void saveSelectedPackageType(String type) {
        getSharedPreferences("allscan_prefs", MODE_PRIVATE).edit().putString("selected_package_type", type).apply();
    }

    private String loadSelectedPackageType() {
        return getSharedPreferences("allscan_prefs", MODE_PRIVATE).getString("selected_package_type", null);
    }

    private void saveBarcodeEnabled() {
        getSharedPreferences("allscan_prefs", MODE_PRIVATE).edit().putBoolean("barcode_enabled", isBarcodeEnabled).apply();
    }

    private boolean getBarcodeEnabled() {
        return getSharedPreferences("allscan_prefs", MODE_PRIVATE).getBoolean("barcode_enabled", true);
    }

    private String loadSavedUpdateQuantityEnabled() {
        return getSharedPreferences("allscan_prefs", MODE_PRIVATE).getString("update_quantity_enabled", null);
    }

    private void updatePackageTypeUI(String type) {
        if (type == null) return;

        switch (type.toLowerCase()) {
            case "shipper":
                packageTypeGroup.check(R.id.rb_shipper);
                break;

            case "box":
                packageTypeGroup.check(R.id.rb_box);
                break;

            case "strip":
                packageTypeGroup.check(R.id.rb_strip);
                break;
        }
    }

    private void showEmptyResultDialog(OfflineResult offlineResult, String bitmapPath, String[] barcodes) {
        AlertDialog.Builder builder = new AlertDialog.Builder(this);
        isPopupOpen = true;
        builder.setTitle("Empty Scan Result");
        builder.setMessage("The batch number or scan result is empty.\nDo you want to enter manually?");

        // YES → Send empty result to Flutter
        builder.setPositiveButton("Yes", (dialog, which) -> {
            sendResultToFlutter(offlineResult, bitmapPath, barcodes);
        });

        // NO → Stay in SDK, let user rescan
        builder.setNegativeButton("No", (dialog, which) -> {
            dialog.dismiss();
        });

        builder.setOnDismissListener(dialogInterface -> {
            isPopupOpen = false;
            Log.d("CameraOrboActivity", "Marked pop up closed -->" + isPopupOpen);
        });

        builder.setCancelable(false);
        AlertDialog dialog = builder.create();
        dialog.show();

        // Auto dismiss after 5 seconds if user does nothing
        new Handler(Looper.getMainLooper()).postDelayed(() -> {
            if (dialog.isShowing()) {
                dialog.dismiss();
            }
        }, 5000);
    }

}