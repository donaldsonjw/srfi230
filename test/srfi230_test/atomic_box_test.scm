(module atomic-box-test
   (library btest srfi230 pthread)
   (export atomic-box-tests))

(define-test-suite atomic-box-tests

   (test "make-atomic-box creates a box"
      (let ((b (make-atomic-box 'hello)))
         (assert-true (atomic-box? b))))

   (test "atomic-box-ref returns initial value"
      (let ((b (make-atomic-box 42)))
         (assert-equal? (atomic-box-ref b) 42)))

   (test "atomic-box-set! changes the value"
      (let ((b (make-atomic-box 'a)))
         (atomic-box-set! b 'b)
         (assert-equal? (atomic-box-ref b) 'b)))

   (test "atomic-box-swap! returns old and sets new"
      (let ((b (make-atomic-box 'old)))
         (assert-equal? (atomic-box-swap! b 'new) 'old)
         (assert-equal? (atomic-box-ref b) 'new)))

   (test "atomic-box-compare-and-swap! succeeds on match"
      (let ((b (make-atomic-box 'expect)))
         (let ((actual (atomic-box-compare-and-swap! b 'expect 'desired)))
            (assert-equal? actual 'expect)
            (assert-equal? (atomic-box-ref b) 'desired))))

   (test "atomic-box-compare-and-swap! fails on mismatch"
      (let ((b (make-atomic-box 'actual)))
         (let ((result (atomic-box-compare-and-swap! b 'wrong 'desired)))
            (assert-equal? result 'actual)
            (assert-equal? (atomic-box-ref b) 'actual))))

   (test "atomic-box-ref with memory order"
      (let ((b (make-atomic-box 99)))
         (assert-equal? (atomic-box-ref b 'acquire) 99)))

   (test "concurrent CAS increment on atomic-box"
      (let ((box (make-atomic-box 0))
            (threads '()))
         (do ((i 0 (+ i 1)))
             ((= i 10))
            (let ((t (instantiate::pthread
                        (body (lambda ()
                                 (do ((j 0 (+ j 1)))
                                     ((= j 1000))
                                    (let loop ()
                                       (let* ((old (atomic-box-ref box))
                                              (actual (atomic-box-compare-and-swap! box old (+ old 1))))
                                          (unless (eq? actual old)
                                             (loop))))))))))
               (set! threads (cons t threads))
               (thread-start-joinable! t)))
         (for-each thread-join! threads)
         (assert-equal? (atomic-box-ref box) 10000))))
