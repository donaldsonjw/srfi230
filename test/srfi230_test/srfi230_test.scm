(module srfi230-test
   (import atomic-flag-test
           atomic-box-test
           atomic-fxbox-test
           atomic-pair-test
           atomic-fence-test)
   (main main)
   (library btest srfi230 pthread))

(define-test-suite srfi230-tests)

(define (main args)
   (let ((b (make-atomic-fxbox 0)))
         (assert-true (atomic-fxbox? b)))
   (suite-add-subsuite! srfi230-tests atomic-flag-tests)
   (suite-add-subsuite! srfi230-tests atomic-box-tests)
   (suite-add-subsuite! srfi230-tests atomic-fxbox-tests)
   (suite-add-subsuite! srfi230-tests atomic-pair-tests)
   (suite-add-subsuite! srfi230-tests atomic-fence-tests)
   (let ((tr (instantiate::terminal-test-runner (suite srfi230-tests))))
      (if (test-runner-execute tr #t) 0 -1)))
