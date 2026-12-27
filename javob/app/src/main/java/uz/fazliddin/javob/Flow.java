package uz.fazliddin.javob;

final class Flow {
    static final int WAIT_MS = 5000;
    Phase phase = Phase.READY;

    enum Action {
        NONE,
        TIMER,
        START,
        CANCEL,
        END,
        INTERRUPT
    }

    enum Phase {
        READY,
        RING,
        REQUEST,
        PLAY,
        BUSY
    }

    boolean request(boolean ringing) {
        if (!ringing || phase != Phase.RING) {
            return false;
        }
        phase = Phase.REQUEST;
        return true;
    }

    Action update(int state) {
        Phase current = phase;
        if (state == 0) {
            phase = Phase.READY;
            if (current == Phase.RING) {
                return Action.CANCEL;
            }
            if (current == Phase.REQUEST || current == Phase.PLAY) {
                return Action.END;
            }
        } else if (state == 1) {
            if (current == Phase.READY) {
                phase = Phase.RING;
                return Action.TIMER;
            }
            if (current == Phase.PLAY) {
                phase = Phase.BUSY;
                return Action.INTERRUPT;
            }
        } else if (state == 2) {
            if (current == Phase.REQUEST) {
                phase = Phase.PLAY;
                return Action.START;
            }
            if (current != Phase.PLAY) {
                phase = Phase.BUSY;
                if (current == Phase.RING) {
                    return Action.CANCEL;
                }
            }
        }
        return Action.NONE;
    }
}
