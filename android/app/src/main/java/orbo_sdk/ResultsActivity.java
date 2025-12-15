package orbo_sdk;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.drawable.Drawable;
import android.os.Bundle;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.appcompat.app.AppCompatActivity;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;

import com.bumptech.glide.Glide;
import com.bumptech.glide.load.DataSource;
import com.bumptech.glide.load.engine.DiskCacheStrategy;
import com.bumptech.glide.load.engine.GlideException;
import com.bumptech.glide.request.RequestListener;
import com.bumptech.glide.request.target.Target;
import com.allscan.invoiceverification.invoice_verification_mobile.R;

import java.io.File;
import java.util.ArrayList;
import java.util.List;

public class ResultsActivity extends AppCompatActivity {
    private RecyclerView recyclerView;
    private ResultsAdapter adapter;
    private List<CapturedResult> results;
    private List<String> tempFiles = new ArrayList<>(); // Track files for cleanup

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_results);

        // Getting the results passed from the previous activity
        results = getIntent().getParcelableArrayListExtra("results");
        if (results == null) {
            results = new ArrayList<>();
            Log.w("ResultsActivity", "No results received from intent");
        } else {
            Log.d("ResultsActivity", "Received " + results.size() + " results");
            for (int i = 0; i < results.size(); i++) {
                File file = new File(results.get(i).bitmapPath);
                Log.d("ResultsActivity", "Result #" + (i + 1) + ", bitmapPath: " + results.get(i).bitmapPath + ", exists: " + file.exists() + ", size: " + (file.exists() ? file.length() : 0) + " bytes");
            }
        }

        // Setting up the RecyclerView
        recyclerView = findViewById(R.id.resultsRecyclerView);
        recyclerView.setLayoutManager(new LinearLayoutManager(this));
        adapter = new ResultsAdapter(results);
        recyclerView.setAdapter(adapter);

        // Back button functionality
        findViewById(R.id.btnBack).setOnClickListener(v -> finish());

        // Log all files in capture directory for debugging
        File captureDir = new File(getCacheDir(), "captures");
        File[] files = captureDir.listFiles((dir, name) -> name.endsWith(".jpg"));
        if (files != null && files.length > 0) {
            Log.d("ResultsActivity", "Found " + files.length + " image files in capture directory");
            for (File file : files) {
                Log.d("ResultsActivity", "Capture file: " + file.getAbsolutePath() + ", size: " + file.length() + " bytes");
                Bitmap testBitmap = BitmapFactory.decodeFile(file.getAbsolutePath());
                if (testBitmap != null) {
                    Log.d("ResultsActivity", "Decoded capture file: " + file.getAbsolutePath() + ", dimensions: " + testBitmap.getWidth() + "x" + testBitmap.getHeight());
                    testBitmap.recycle();
                } else {
                    Log.e("ResultsActivity", "Failed to decode capture file: " + file.getAbsolutePath());
                }
            }
        } else {
            Log.w("ResultsActivity", "No image files found in capture directory");
        }
    }

    // Adapter for RecyclerView
    private static class ResultsAdapter extends RecyclerView.Adapter<ResultsAdapter.ViewHolder> {
        private List<CapturedResult> results;
        private List<String> tempFiles;

        public ResultsAdapter(List<CapturedResult> results) {
            this.results = results;
            this.tempFiles = new ArrayList<>();
        }

        @NonNull
        @Override
        public ViewHolder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
            View view = LayoutInflater.from(parent.getContext())
                    .inflate(R.layout.item_result, parent, false);
            return new ViewHolder(view);
        }

        @Override
        public void onBindViewHolder(@NonNull ViewHolder holder, int position) {
            CapturedResult result = results.get(position);
            int captureNumber = position + 1;

            // Set the result position
            holder.tvPosition.setText("Result #" + captureNumber);

            // Load image if bitmapPath is available
            if (result.bitmapPath != null) {
                File file = new File(result.bitmapPath);
                if (file.exists()) {
                    tempFiles.add(result.bitmapPath); // Track for cleanup
                    Log.d("ResultsActivity", "Loading image for capture #" + captureNumber + ", path: " + result.bitmapPath + ", size: " + file.length() + " bytes");
                    // Verify file content
                    Bitmap testBitmap = BitmapFactory.decodeFile(result.bitmapPath);
                    if (testBitmap != null) {
                        Log.d("ResultsActivity", "Decoded bitmap for capture #" + captureNumber + ", dimensions: " + testBitmap.getWidth() + "x" + testBitmap.getHeight());
                        testBitmap.recycle();
                    } else {
                        Log.e("ResultsActivity", "Failed to decode bitmap for capture #" + captureNumber + ", path: " + result.bitmapPath);
                    }
                    Glide.with(holder.itemView.getContext())
                            .load(file)
                            .diskCacheStrategy(DiskCacheStrategy.NONE)
                            .skipMemoryCache(true)
                            .error(R.drawable.placeholder) // Replace with your placeholder drawable
                            .listener(new RequestListener<Drawable>() {
                                @Override
                                public boolean onLoadFailed(@Nullable GlideException e, Object model, Target<Drawable> target, boolean isFirstResource) {
                                    Log.e("ResultsActivity", "Glide failed to load image for capture #" + captureNumber + ", path: " + result.bitmapPath + ", error: " + (e != null ? e.getMessage() : "unknown"));
                                    return false;
                                }

                                @Override
                                public boolean onResourceReady(Drawable resource, Object model, Target<Drawable> target, DataSource dataSource, boolean isFirstResource) {
                                    Log.d("ResultsActivity", "Glide successfully loaded image for capture #" + captureNumber + ", path: " + result.bitmapPath);
                                    return false;
                                }
                            })
                            .into(holder.imgCaptured);
                } else {
                    Log.e("ResultsActivity", "File not found for capture #" + captureNumber + ", path: " + result.bitmapPath);
                    holder.imgCaptured.setImageResource(R.drawable.placeholder); // Replace with your placeholder
                }
            } else {
                Log.e("ResultsActivity", "bitmapPath is null for capture #" + captureNumber);
                holder.imgCaptured.setImageResource(R.drawable.placeholder); // Replace with your placeholder
            }

            // Set text values for batch, MRP, expiry, and manufacturing date
            if (result.result != null) {
                holder.tvBatch.setText("Batch: " + getValueOrDash(result.result.getBatch_no()));
                holder.tvMrp.setText("MRP: " + getValueOrDash(result.result.getMrp()));
                holder.tvExpiry.setText("Expiry: " + getValueOrDash(result.result.getExp_date()));
                holder.tvMfg.setText("Mfg: " + getValueOrDash(result.result.getMfg_date()));
            } else {
                Log.e("ResultsActivity", "ResultData is null for capture #" + captureNumber);
                holder.tvBatch.setText("Batch: -");
                holder.tvMrp.setText("MRP: -");
                holder.tvExpiry.setText("Expiry: -");
                holder.tvMfg.setText("Mfg: -");
            }

            // Set barcode list if available
            if (result.barcodes != null && result.barcodes.length > 0) {
                StringBuilder barcodeText = new StringBuilder("Barcodes:\n");
                for (String barcode : result.barcodes) {
                    if (!barcode.isEmpty()) {
                        barcodeText.append(barcode).append("\n");
                    }
                }
                holder.tvBarcodes.setText(barcodeText.toString());
                holder.tvBarcodes.setVisibility(View.VISIBLE);
            } else {
                holder.tvBarcodes.setVisibility(View.GONE);
            }
        }

        @Override
        public int getItemCount() {
            return results.size();
        }

        // Helper method to return a value or "-" if the value is empty or null
        private String getValueOrDash(String value) {
            return (value == null || value.isEmpty()) ? "-" : value;
        }

        // ViewHolder class for the RecyclerView
        static class ViewHolder extends RecyclerView.ViewHolder {
            ImageView imgCaptured;
            TextView tvPosition;
            TextView tvBatch;
            TextView tvMrp;
            TextView tvExpiry;
            TextView tvMfg;
            TextView tvBarcodes;

            public ViewHolder(@NonNull View itemView) {
                super(itemView);
                imgCaptured = itemView.findViewById(R.id.imgCaptured);
                tvPosition = itemView.findViewById(R.id.tvPosition);
                tvBatch = itemView.findViewById(R.id.tvBatch);
                tvMrp = itemView.findViewById(R.id.tvMrp);
                tvExpiry = itemView.findViewById(R.id.tvExpiry);
                tvMfg = itemView.findViewById(R.id.tvMfg);
                tvBarcodes = itemView.findViewById(R.id.tvBarcodes);
            }
        }

        // Expose tempFiles for cleanup
        public List<String> getTempFiles() {
            return tempFiles;
        }
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        // Clean up temporary files
        File captureDir = new File(getCacheDir(), "captures");
        File[] files = captureDir.listFiles((dir, name) -> name.endsWith(".jpg"));
        if (files != null) {
            for (File file : files) {
                if (file.exists()) {
                    if (file.delete()) {
                        Log.d("ResultsActivity", "Deleted file: " + file.getAbsolutePath());
                    } else {
                        Log.e("ResultsActivity", "Failed to delete file: " + file.getAbsolutePath());
                    }
                }
            }
        }
        // Clear tempFiles list
        tempFiles.clear();
    }
}