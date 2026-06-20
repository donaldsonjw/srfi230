(module configure
   (main main))


(define *native-build* #unspecified)
(define *jvm-build* #unspecified)
(define *remaining-args* #unspecified)
(define *prefix* "/usr/local")
(define *cx16-flag* "")
(define *have-atomics* #f)

(define (parse-args args)
   (args-parse (cdr args)
      (section "Help")
      ((("--help")
        (help "--help" "This help message"))
       (args-parse-usage #f))
      (section "Backend")
      ((("--disable-native")
        (help "--disable-native" "disable native backend build"))
       (set! *native-build* #f))
      ((("--disable-jvm")
        (help "--disable-jvm" "disable jvm backend build"))
       (set! *jvm-build* #f))
      (("--prefix=?prefix" (help "the installation prefix [default /usr/local]"))
       (set! *prefix* prefix))
      (else
       (print "illegal argument '" else "'. Usage:")
       (args-parse-usage #f)
       (exit -1))))

(define (auto-config)
   (when (eq? *native-build* #unspecified)
      (set!  *native-build* (build-and-exec hello-module)))
   (when (eq? *jvm-build* #unspecified)
      (set! *jvm-build* (build-and-exec hello-module "-jvm"))))

(define (check-c-compiles src . cflags)
   (let* ((tempdir ".autoconf")
          (tempsrc "conftest.c")
          (tempexe "conftest"))
      (make-directory tempdir)
      (chdir tempdir)
      (with-output-to-file tempsrc
         (lambda () (display src)))
      (unwind-protect
         (let ((cc (or (sh "bigloo" "-eval"
                          "(print (bigloo-config 'c-compiler)) (exit 0)" '-q)
                       "gcc")))
            (and (apply sh (append (list cc) cflags (list "-o" tempexe tempsrc)))
                 #t))
         (begin
            (chdir "..")
            (sh "rm" "-rf" tempdir)))))

(define atomic-test-src
   "int main() {
      long x = 0;
      __atomic_store_n(&x, 1, __ATOMIC_SEQ_CST);
      long r = __atomic_load_n(&x, __ATOMIC_SEQ_CST);
      __atomic_fetch_add(&x, 1, __ATOMIC_SEQ_CST);
      long e = 1, d = 2;
      __atomic_compare_exchange_n(&x, &e, d, 0, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST);
      __atomic_thread_fence(__ATOMIC_SEQ_CST);
      return 0;
   }")

(define (main args)
   (parse-args args)
   (auto-config)
   ;; check for gcc atomic intrinsics
   (set! *have-atomics* (check-c-compiles atomic-test-src))
   (unless *have-atomics*
      (printf "ERROR: compiler does not support __atomic builtins~%")
      (exit 1))
   ;; check architecture for 128-bit CAS
   (let ((arch (or (sh "uname" '-m) "")))
      (when (string=? arch "x86_64")
         (set! *cx16-flag* "-mcx16")))
   (with-output-to-file "Makefile.config"
      (lambda ()
         (printf "SUPPORT_NATIVE=~a~%" *native-build*)
         (printf "SUPPORT_JVM=~a~%" *jvm-build*)
         (printf "INSTALL_PREFIX=~a~%" *prefix*)
         (printf "CX16FLAG=~a~%" *cx16-flag*)))
   ;; generate lib.init from lib.init.in
   (let ((init-in (call-with-input-file "src/lib/srfi230/lib.init.in" read-string)))
      (with-output-to-file "src/lib/srfi230/lib.init"
         (lambda ()
            (display (pregexp-replace* "@CX16FLAG@"
                        (pregexp-replace* "@VERSION@" init-in "0.1.0")
                        *cx16-flag*)))))
   (printf "** Configuration Summary **~%~%")
   (printf "supported backends....... ~(, ) ~%" (append (if *native-build* '(native) '())
                                               (if *jvm-build* '(jvm) '())))
   (printf "install prefix........... ~a ~%" *prefix*)
   (printf "gcc atomic intrinsics.... ~a ~%" (if *have-atomics* "yes" "no"))
   (printf "cx16 flag................ ~a ~%" *cx16-flag*)
   (printf "~%"))


(define (ends-with-quote? val::symbol)
   (let ((str (symbol->string val)))
      (char=? #\' (string-ref str
                     (- (string-length str) 1)))))

(define (sh->string obj)
   (match-case obj
      ((quote (and ?a
                   (? symbol?)
                   (? ends-with-quote?)))
       (format "'~a'" (let ((str (symbol->string a)))
                         (substring str 0 (- (string-length str) 1)))))
      ((and ?a (? symbol?))
       (symbol->string a))
      ((and ?a (or (? string?) (? number?)))
       (format "~a" a))
      (else
       (error "sh" "invalid syntax" obj))))

(define (string-trim str)
   (list-ref (pregexp-match "\\s*(.*)\\s*" str) 1))

(define (sh cmd . args)
   (let* ((proc-args (append (map sh->string (cons cmd args))
                        '(:output :pipe :error :pipe :wait #t)))
          (proc (apply run-process proc-args))
          (exit-status (process-exit-status proc))
          (out (process-output-port proc))
          (err (process-error-port proc)))
      (unwind-protect
         (if (and (number? exit-status) (= exit-status 0))
             (string-trim (read-string out))
             #f)
         (begin
            (close-input-port out)
            (close-input-port err)))))


(define (build-and-exec scm-src . args)
   (let* ((tempdir ".autoconf")
          (tempexe  (symbol->string (gensym "autoconfig")))
          (tempsrc (string-append tempexe ".scm")))
      (make-directory tempdir)
      (chdir tempdir)
      (with-output-to-file tempsrc
         (lambda () (display scm-src)))
      (unwind-protect
         (and (apply sh
                 (append (cons* "bigloo" "-s" args)
                    (list "-o" tempexe tempsrc)))
              (sh (format "./~a" tempexe)))
         (begin
            (chdir "..")
            (sh "rm" "-rf" tempdir)))))

(define hello-module
   "(module hello
      (main main))

    (define (main args)
      (print \"true\"))")