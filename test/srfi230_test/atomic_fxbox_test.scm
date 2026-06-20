(module atomic-fxbox-test
   (library btest srfi230 pthread)
   (export atomic-fxbox-tests))

(define-test-suite atomic-fxbox-tests

   (test "make-atomic-fxbox creates a fxbox"
      (let ((b (make-atomic-fxbox 0)))
         (assert-true (atomic-fxbox? b))))

   (test "atomic-fxbox-ref returns initial value"
      (let ((b (make-atomic-fxbox 100)))
         (assert-equal? (atomic-fxbox-ref b) 100)))

   (test "atomic-fxbox-set! changes value"
      (let ((b (make-atomic-fxbox 0)))
         (atomic-fxbox-set! b 42)
         (assert-equal? (atomic-fxbox-ref b) 42)))

   (test "atomic-fxbox-swap! returns old and sets new"
      (let ((b (make-atomic-fxbox 10)))
         (assert-equal? (atomic-fxbox-swap! b 20) 10)
         (assert-equal? (atomic-fxbox-ref b) 20)))

   (test "atomic-fxbox-compare-and-swap! succeeds"
      (let ((b (make-atomic-fxbox 5)))
         (assert-equal? (atomic-fxbox-compare-and-swap! b 5 10) 5)
         (assert-equal? (atomic-fxbox-ref b) 10)))

   (test "atomic-fxbox-compare-and-swap! fails"
      (let ((b (make-atomic-fxbox 5)))
         (assert-equal? (atomic-fxbox-compare-and-swap! b 99 10) 5)
         (assert-equal? (atomic-fxbox-ref b) 5)))

   (test "atomic-fxbox+/fetch! adds and returns old"
      (let ((b (make-atomic-fxbox 10)))
         (assert-equal? (atomic-fxbox+/fetch! b 5) 10)
         (assert-equal? (atomic-fxbox-ref b) 15)))

   (test "atomic-fxbox-/fetch! subtracts and returns old"
      (let ((b (make-atomic-fxbox 10)))
         (assert-equal? (atomic-fxbox-/fetch! b 3) 10)
         (assert-equal? (atomic-fxbox-ref b) 7)))

   (test "atomic-fxbox-and/fetch! bitwise ands and returns old"
      (let ((b (make-atomic-fxbox #xff)))
         (assert-equal? (atomic-fxbox-and/fetch! b #x0f) #xff)
         (assert-equal? (atomic-fxbox-ref b) #x0f)))

   (test "atomic-fxbox-ior/fetch! bitwise ors and returns old"
      (let ((b (make-atomic-fxbox #xf0)))
         (assert-equal? (atomic-fxbox-ior/fetch! b #x0f) #xf0)
         (assert-equal? (atomic-fxbox-ref b) #xff)))

   (test "atomic-fxbox-xor/fetch! bitwise xors and returns old"
      (let ((b (make-atomic-fxbox #xff)))
         (assert-equal? (atomic-fxbox-xor/fetch! b #x0f) #xff)
         (assert-equal? (atomic-fxbox-ref b) #xf0)))

   (test "concurrent increment"
      (let ((counter (make-atomic-fxbox 0))
            (threads '()))
         (do ((i 0 (+ i 1)))
             ((= i 10))
            (let ((t (instantiate::pthread
                        (body (lambda ()
                                 (do ((j 0 (+ j 1)))
                                     ((= j 1000))
                                    (atomic-fxbox+/fetch! counter 1)))))))
               (set! threads (cons t threads))
               (thread-start-joinable! t)))
         (for-each thread-join! threads)
         (assert-equal? (atomic-fxbox-ref counter) 10000)))

   (test "concurrent CAS increment on atomic-fxbox"
      (let ((counter (make-atomic-fxbox 0))
            (threads '()))
         (do ((i 0 (+ i 1)))
             ((= i 10))
            (let ((t (instantiate::pthread
                        (body (lambda ()
                                 (do ((j 0 (+ j 1)))
                                     ((= j 1000))
                                    (let loop ()
                                       (let* ((old (atomic-fxbox-ref counter))
                                              (actual (atomic-fxbox-compare-and-swap! counter old (+ old 1))))
                                          (unless (= actual old)
                                             (loop))))))))))
               (set! threads (cons t threads))
               (thread-start-joinable! t)))
         (for-each thread-join! threads)
         (assert-equal? (atomic-fxbox-ref counter) 10000))))
