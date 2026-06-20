(module atomic-fence-test
   (library btest srfi230)
   (export atomic-fence-tests))

(define-test-suite atomic-fence-tests

   (test "atomic-fence does not error"
      (atomic-fence 'sequentially-consistent)
      (assert-true #t))

   (test "atomic-fence with all memory orders"
      (atomic-fence 'relaxed)
      (atomic-fence 'acquire)
      (atomic-fence 'release)
      (atomic-fence 'acquire-release)
      (atomic-fence 'sequentially-consistent)
      (assert-true #t)))
