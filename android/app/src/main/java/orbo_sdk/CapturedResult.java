package orbo_sdk;

import android.os.Parcel;
import android.os.Parcelable;

public class CapturedResult implements Parcelable {
    public String bitmapPath;
    public ResultData result; // Changed from OfflineResult to ResultData
    public String[] barcodes;

    public CapturedResult() {
    }

    protected CapturedResult(Parcel in) {
        bitmapPath = in.readString();
        result = in.readParcelable(ResultData.class.getClassLoader());
        barcodes = in.createStringArray();
    }

    public static final Creator<CapturedResult> CREATOR = new Creator<CapturedResult>() {
        @Override
        public CapturedResult createFromParcel(Parcel in) {
            return new CapturedResult(in);
        }

        @Override
        public CapturedResult[] newArray(int size) {
            return new CapturedResult[size];
        }
    };

    @Override
    public int describeContents() {
        return 0;
    }

    @Override
    public void writeToParcel(Parcel dest, int flags) {
        dest.writeString(bitmapPath);
        dest.writeParcelable(result, flags);
        dest.writeStringArray(barcodes);
    }
}