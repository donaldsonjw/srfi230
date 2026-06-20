package bigloo.lib.srfi230;

import java.lang.invoke.VarHandle;

public class Atomic {
    public static final int RELAXED = 0;
    public static final int ACQUIRE = 1;
    public static final int RELEASE = 2;
    public static final int ACQUIRE_RELEASE = 3;
    public static final int SEQUENTIALLY_CONSISTENT = 4;

    public static void fence(int order) {
        switch (order) {
            case RELAXED -> {}
            case ACQUIRE -> VarHandle.acquireFence();
            case RELEASE -> VarHandle.releaseFence();
            default -> VarHandle.fullFence();
        }
    }
}
