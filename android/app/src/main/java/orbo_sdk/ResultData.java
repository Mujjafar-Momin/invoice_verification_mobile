package orbo_sdk;

import android.os.Parcel;
import android.os.Parcelable;

import com.e.orbocropmodule.OfflineResult;

public class ResultData implements Parcelable {
    private String batchNo;
    private String mrp;
    private String expDate;
    private String mfgDate;

    // Constructor from OfflineResult
    public ResultData(OfflineResult offlineResult) {
        this.batchNo = offlineResult != null ? offlineResult.getBatch_no() : "";
        this.mrp = offlineResult != null ? offlineResult.getMrp() : "";
        this.expDate = offlineResult != null ? offlineResult.getExp_date() : "";
        this.mfgDate = offlineResult != null ? offlineResult.getMfg_date() : "";
    }

    // Getters (match OfflineResult method names for compatibility)
    public String getBatch_no() {
        return batchNo != null ? batchNo : "";
    }

    public String getMrp() {
        return mrp != null ? mrp : "";
    }

    public String getExp_date() {
        return expDate != null ? expDate : "";
    }

    public String getMfg_date() {
        return mfgDate != null ? mfgDate : "";
    }

    protected ResultData(Parcel in) {
        batchNo = in.readString();
        mrp = in.readString();
        expDate = in.readString();
        mfgDate = in.readString();
    }

    public static final Creator<ResultData> CREATOR = new Creator<ResultData>() {
        @Override
        public ResultData createFromParcel(Parcel in) {
            return new ResultData(in);
        }

        @Override
        public ResultData[] newArray(int size) {
            return new ResultData[size];
        }
    };

    @Override
    public int describeContents() {
        return 0;
    }

    @Override
    public void writeToParcel(Parcel dest, int flags) {
        dest.writeString(batchNo);
        dest.writeString(mrp);
        dest.writeString(expDate);
        dest.writeString(mfgDate);
    }
}