package bigloo.lib.srfi230;

import java.lang.invoke.VarHandle;

public class Atomic {
    public static void fence() {
        VarHandle.fullFence();
    }
}
