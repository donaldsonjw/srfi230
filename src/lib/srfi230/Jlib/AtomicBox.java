package bigloo.lib.srfi230;

import java.util.concurrent.atomic.AtomicReference;

public class AtomicBox {
    private final AtomicReference<Object> val;

    public AtomicBox(Object initial) {
        val = new AtomicReference<>(initial);
    }

    public Object ref() { return val.get(); }
    public void set(Object v) { val.set(v); }
    public Object swap(Object v) { return val.getAndSet(v); }

    public Object compareAndSwap(Object expected, Object desired) {
        Object witness = val.compareAndExchange(expected, desired);
        return witness;
    }

    public static boolean isInstance(Object obj) {
        return obj instanceof AtomicBox;
    }
}
