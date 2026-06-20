(module atomic-flag-test
   (library btest srfi230 pthread)
   (export atomic-flag-tests))

(define-test-suite atomic-flag-tests

   (test "make-atomic-flag creates a flag"
      (let ((f (make-atomic-flag)))
         (assert-true (atomic-flag? f))))

   (test "atomic-flag initially clear (test-and-set! returns #f)"
      (let ((f (make-atomic-flag)))
         (assert-false (atomic-flag-test-and-set! f))))

   (test "atomic-flag-test-and-set! returns #t when already set"
      (let ((f (make-atomic-flag)))
         (atomic-flag-test-and-set! f)
         (assert-true (atomic-flag-test-and-set! f))))

   (test "atomic-flag-clear! resets the flag"
      (let ((f (make-atomic-flag)))
         (atomic-flag-test-and-set! f)
         (atomic-flag-clear! f)
         (assert-false (atomic-flag-test-and-set! f))))

   (test "atomic-flag-test-and-set! with memory order"
      (let ((f (make-atomic-flag)))
         (assert-false (atomic-flag-test-and-set! f 'sequentially-consistent))
         (assert-true (atomic-flag-test-and-set! f 'relaxed))))

   (test "spinlock via atomic-flag under contention"
      (let ((flag (make-atomic-flag))
            (counter 0)
            (threads '()))
         (do ((i 0 (+ i 1)))
             ((= i 10))
            (let ((t (instantiate::pthread
                        (body (lambda ()
                                 (do ((j 0 (+ j 1)))
                                     ((= j 1000))
                                    (let loop ()
                                       (when (atomic-flag-test-and-set! flag)
                                          (loop)))
                                    (set! counter (+ counter 1))
                                    (atomic-flag-clear! flag)))))))
               (set! threads (cons t threads))
               (thread-start-joinable! t)))
         (for-each thread-join! threads)
         (assert-equal? counter 10000))))
