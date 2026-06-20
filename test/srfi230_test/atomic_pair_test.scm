(module atomic-pair-test
   (library btest srfi230)
   (export atomic-pair-tests))

(define-test-suite atomic-pair-tests

   (test "make-atomic-pair creates a pair"
      (let ((p (make-atomic-pair 'a 'b)))
         (assert-true (atomic-pair? p))))

   (test "atomic-pair-ref returns both values"
      (let ((p (make-atomic-pair 'x 'y)))
         (receive (car cdr)
            (atomic-pair-ref p)
            (assert-equal? car 'x)
            (assert-equal? cdr 'y))))

   (test "atomic-pair-set! changes both values"
      (let ((p (make-atomic-pair 'a 'b)))
         (atomic-pair-set! p 'c 'd)
         (receive (car cdr)
            (atomic-pair-ref p)
            (assert-equal? car 'c)
            (assert-equal? cdr 'd))))

   (test "atomic-pair-swap! returns old and sets new"
      (let ((p (make-atomic-pair 'a 'b)))
         (receive (old-car old-cdr)
            (atomic-pair-swap! p 'c 'd)
            (assert-equal? old-car 'a)
            (assert-equal? old-cdr 'b))
         (receive (car cdr)
            (atomic-pair-ref p)
            (assert-equal? car 'c)
            (assert-equal? cdr 'd))))

   (test "atomic-pair-compare-and-swap! succeeds on match"
      (let ((p (make-atomic-pair 'a 'b)))
         (receive (act-car act-cdr)
            (atomic-pair-compare-and-swap! p 'a 'b 'c 'd)
            (assert-equal? act-car 'a)
            (assert-equal? act-cdr 'b))
         (receive (car cdr)
            (atomic-pair-ref p)
            (assert-equal? car 'c)
            (assert-equal? cdr 'd))))

   (test "atomic-pair-compare-and-swap! fails on mismatch"
      (let ((p (make-atomic-pair 'a 'b)))
         (receive (act-car act-cdr)
            (atomic-pair-compare-and-swap! p 'x 'y 'c 'd)
            (assert-equal? act-car 'a)
            (assert-equal? act-cdr 'b))
         (receive (car cdr)
            (atomic-pair-ref p)
            (assert-equal? car 'a)
            (assert-equal? cdr 'b)))))
