package uz.fazliddin.javob;

import static uz.fazliddin.javob.Flow.Action.*;

class FlowTest {
    public static void main(String[] args) {
        Flow f = new Flow();
        assert Flow.WAIT_MS == 5000;
        for (int n = 0; n < 100; n++) {
            assert f.update(1) == TIMER;
            assert f.update(1) == NONE;
            assert f.request(true);
            assert f.update(2) == START;
            assert f.update(2) == NONE;
            assert f.update(0) == END;
        }
        assert f.update(1) == TIMER;
        assert f.update(2) == CANCEL;
        assert !f.request(true);
        assert f.update(1) == NONE;
        f.update(0);
        assert f.update(1) == TIMER;
        assert f.update(0) == CANCEL;
        assert !f.request(false);
        assert f.update(2) == NONE;
        assert f.update(1) == NONE;
        f.update(0);
        assert f.update(1) == TIMER;
        assert f.request(true);
        assert f.update(2) == START;
        assert f.update(1) == INTERRUPT;
        assert f.update(2) == NONE;
        f.update(0);
        assert f.update(1) == TIMER;
        System.out.println("PASS: 100 cycles, duplicate events, manual answer, cancelled, outgoing, second call");
    }
}
