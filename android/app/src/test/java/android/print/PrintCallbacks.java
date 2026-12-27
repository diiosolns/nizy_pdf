package android.print;

import java.util.List;

/** Android's print screen, for tests. Only this package may create its callbacks. */
public final class PrintCallbacks {
    private PrintCallbacks() {}

    public static PrintDocumentAdapter.LayoutResultCallback layout(List<Object> results) {
        return new PrintDocumentAdapter.LayoutResultCallback() {
            @Override
            public void onLayoutFinished(PrintDocumentInfo info, boolean changed) {
                results.add(info);
            }
        };
    }

    public static PrintDocumentAdapter.WriteResultCallback write(List<Object> results) {
        return new PrintDocumentAdapter.WriteResultCallback() {
            @Override
            public void onWriteFinished(PageRange[] pages) {
                results.add("finished");
            }

            @Override
            public void onWriteFailed(CharSequence error) {
                results.add("failed");
            }

            @Override
            public void onWriteCancelled() {
                results.add("cancelled");
            }
        };
    }
}
