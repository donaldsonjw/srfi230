#|
srfi230

Copyright 2026, Joseph Donaldson

|#

(module srfi230.lib
   (extern
      (include "bgl_srfi230.h")
      ;; atomic flag
      (type atomic-flag* (opaque) "bgl_srfi230_atomic_flag_t*")
      (macro $srfi230-make-atomic-flag::atomic-flag* ()
         "bgl_srfi230_make_atomic_flag")
      (macro $srfi230-atomic-flag-test-and-set!::bool (::atomic-flag* ::int)
         "BGL_SRFI230_ATOMIC_FLAG_TEST_AND_SET")
      (macro $srfi230-atomic-flag-clear!::obj (::atomic-flag* ::int)
         "BGL_SRFI230_ATOMIC_FLAG_CLEAR")
      ;; atomic box
      (type atomic-box* (opaque) "bgl_srfi230_atomic_box_t*")
      (macro $srfi230-make-atomic-box::atomic-box* (::obj)
         "bgl_srfi230_make_atomic_box")
      (macro $srfi230-atomic-box-ref::obj (::atomic-box* ::int)
         "BGL_SRFI230_ATOMIC_BOX_REF")
      (macro $srfi230-atomic-box-set!::obj (::atomic-box* ::obj ::int)
         "BGL_SRFI230_ATOMIC_BOX_SET")
      (macro $srfi230-atomic-box-swap!::obj (::atomic-box* ::obj ::int)
         "BGL_SRFI230_ATOMIC_BOX_SWAP")
      (macro $srfi230-atomic-box-compare-and-swap!::obj (::atomic-box* ::obj ::obj ::int)
         "BGL_SRFI230_ATOMIC_BOX_CAS")
      ;; atomic fxbox
      (type atomic-fxbox* (opaque) "bgl_srfi230_atomic_fxbox_t*")
      (macro $srfi230-make-atomic-fxbox::atomic-fxbox* (::long)
         "bgl_srfi230_make_atomic_fxbox")
      (macro $srfi230-atomic-fxbox-ref::long (::atomic-fxbox* ::int)
         "BGL_SRFI230_ATOMIC_FXBOX_REF")
      (macro $srfi230-atomic-fxbox-set!::obj (::atomic-fxbox* ::long ::int)
         "BGL_SRFI230_ATOMIC_FXBOX_SET")
      (macro $srfi230-atomic-fxbox-swap!::long (::atomic-fxbox* ::long ::int)
         "BGL_SRFI230_ATOMIC_FXBOX_SWAP")
      (macro $srfi230-atomic-fxbox-compare-and-swap!::long (::atomic-fxbox* ::long ::long ::int)
         "BGL_SRFI230_ATOMIC_FXBOX_CAS")
      (macro $srfi230-atomic-fxbox-add-fetch!::long (::atomic-fxbox* ::long ::int)
         "BGL_SRFI230_ATOMIC_FXBOX_ADD")
      (macro $srfi230-atomic-fxbox-sub-fetch!::long (::atomic-fxbox* ::long ::int)
         "BGL_SRFI230_ATOMIC_FXBOX_SUB")
      (macro $srfi230-atomic-fxbox-and-fetch!::long (::atomic-fxbox* ::long ::int)
         "BGL_SRFI230_ATOMIC_FXBOX_AND")
      (macro $srfi230-atomic-fxbox-ior-fetch!::long (::atomic-fxbox* ::long ::int)
         "BGL_SRFI230_ATOMIC_FXBOX_IOR")
      (macro $srfi230-atomic-fxbox-xor-fetch!::long (::atomic-fxbox* ::long ::int)
         "BGL_SRFI230_ATOMIC_FXBOX_XOR")
      ;; atomic pair
      (type atomic-pair* (opaque) "bgl_srfi230_atomic_pair_t*")
      (macro $srfi230-make-atomic-pair::atomic-pair* (::obj ::obj)
         "bgl_srfi230_make_atomic_pair")
      (macro $srfi230-atomic-pair-set!::void (::atomic-pair* ::obj ::obj ::int)
         "bgl_srfi230_atomic_pair_set")
      (macro $srfi230-atomic-pair-ref::obj (::atomic-pair* ::int)
         "bgl_srfi230_atomic_pair_ref")
      (macro $srfi230-atomic-pair-swap!::obj (::atomic-pair* ::obj ::obj ::int)
         "bgl_srfi230_atomic_pair_swap")
      (macro $srfi230-atomic-pair-cas!::obj (::atomic-pair* ::obj ::obj ::obj ::obj ::int)
         "bgl_srfi230_atomic_pair_cas")
      ;; fence
      (macro $srfi230-atomic-fence::obj (::int)
         "BGL_SRFI230_ATOMIC_FENCE"))

   (java
      (class atomic-flag*
         (constructor create ())
         (method test-and-set::bool (::atomic-flag* ::int) "testAndSet")
         (method flag-clear::void (::atomic-flag* ::int) "clear")
         (method static flag?::bool (::obj) "isInstance")
         "bigloo.lib.srfi230.AtomicFlag")
      (class atomic-box*
         (constructor create (::obj))
         (method box-ref::obj (::atomic-box* ::int) "ref")
         (method box-set::void (::atomic-box* ::obj ::int) "set")
         (method box-swap::obj (::atomic-box* ::obj ::int) "swap")
         (method box-cas::obj (::atomic-box* ::obj ::obj ::int) "compareAndSwap")
         (method static box?::bool (::obj) "isInstance")
         "bigloo.lib.srfi230.AtomicBox")
      (class atomic-fxbox*
         (constructor create (::long))
         (method fxbox-ref::long (::atomic-fxbox* ::int) "ref")
         (method fxbox-set::void (::atomic-fxbox* ::long ::int) "set")
         (method fxbox-swap::long (::atomic-fxbox* ::long ::int) "swap")
         (method fxbox-cas::long (::atomic-fxbox* ::long ::long ::int) "compareAndSwap")
         (method fxbox-add::long (::atomic-fxbox* ::long ::int) "addFetch")
         (method fxbox-sub::long (::atomic-fxbox* ::long ::int) "subFetch")
         (method fxbox-and::long (::atomic-fxbox* ::long ::int) "andFetch")
         (method fxbox-ior::long (::atomic-fxbox* ::long ::int) "iorFetch")
         (method fxbox-xor::long (::atomic-fxbox* ::long ::int) "xorFetch")
         (method static fxbox?::bool (::obj) "isInstance")
         "bigloo.lib.srfi230.AtomicFxbox")
      (class atomic-pair*
         (constructor create (::obj ::obj))
         (method pair-ref::obj (::atomic-pair* ::int) "ref")
         (method pair-set::void (::atomic-pair* ::obj ::obj ::int) "set")
         (method pair-swap::obj (::atomic-pair* ::obj ::obj ::int) "swap")
         (method pair-cas::obj (::atomic-pair* ::obj ::obj ::obj ::obj ::int) "compareAndSwap")
         (method static apair?::bool (::obj) "isInstance")
         "bigloo.lib.srfi230.AtomicPair")
      (class $atomic-ops
         (method static do-fence::void (::int) "fence")
         "bigloo.lib.srfi230.Atomic"))

   (export
      memory-order?
      (inline memory-order->int::int mo)
      make-atomic-flag
      atomic-flag?
      (inline atomic-flag-test-and-set!::bool flag #!optional (mo 'sequentially-consistent))
      (inline atomic-flag-clear! flag #!optional (mo 'sequentially-consistent))
      make-atomic-box
      atomic-box?
      (inline atomic-box-ref::obj box #!optional (mo 'sequentially-consistent))
      (inline atomic-box-set! box val #!optional (mo 'sequentially-consistent))
      (inline atomic-box-swap!::obj box val #!optional (mo 'sequentially-consistent))
      (inline atomic-box-compare-and-swap!::obj box expected desired #!optional (mo 'sequentially-consistent))
      make-atomic-fxbox
      atomic-fxbox?
      (inline atomic-fxbox-ref::long fxbox #!optional (mo 'sequentially-consistent))
      (inline atomic-fxbox-set! fxbox val #!optional (mo 'sequentially-consistent))
      (inline atomic-fxbox-swap!::long fxbox val #!optional (mo 'sequentially-consistent))
      (inline atomic-fxbox-compare-and-swap!::long fxbox expected desired #!optional (mo 'sequentially-consistent))
      (inline atomic-fxbox+/fetch!::long fxbox val #!optional (mo 'sequentially-consistent))
      (inline atomic-fxbox-/fetch!::long fxbox val #!optional (mo 'sequentially-consistent))
      (inline atomic-fxbox-and/fetch!::long fxbox val #!optional (mo 'sequentially-consistent))
      (inline atomic-fxbox-ior/fetch!::long fxbox val #!optional (mo 'sequentially-consistent))
      (inline atomic-fxbox-xor/fetch!::long fxbox val #!optional (mo 'sequentially-consistent))
      make-atomic-pair
      atomic-pair?
      atomic-pair-ref
      atomic-pair-set!
      atomic-pair-swap!
      atomic-pair-compare-and-swap!
      atomic-fence))



(define-inline (memory-order->int mo)
   (case mo
      ((relaxed) 0)
      ((acquire) 1)
      ((release) 2)
      ((acquire-release) 3)
      ((sequentially-consistent) 4)
      (else (error "memory-order" "invalid memory order" mo))))

(define (memory-order? x)
   (and (symbol? x)
        (memq x '(relaxed acquire release acquire-release sequentially-consistent))
        #t))

(define-expander memory-order
   (lambda (x e)
      (match-case x
         ((?- ?sym)
          (case sym
             ((relaxed) (e 0 e))
             ((acquire) (e 1 e))
             ((release) (e 2 e))
             ((acquire-release) (e 3 e))
             ((sequentially-consistent) (e 4 e))
             (else (error "memory-order" "invalid memory order" sym))))
         (else
          (error "memory-order" "bad syntax" x)))))


(define (make-atomic-flag)
   (cond-expand
      (bigloo-c ($srfi230-make-atomic-flag))
      (bigloo-jvm (atomic-flag*-create))))

(define (atomic-flag? obj)
   (cond-expand
      (bigloo-c (atomic-flag*? obj))
      (bigloo-jvm (atomic-flag*-flag? obj))))

(define-inline (atomic-flag-test-and-set! flag::atomic-flag* #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-flag-test-and-set! flag (memory-order->int mo)))
      (bigloo-jvm (atomic-flag*-test-and-set flag (memory-order->int mo)))))

(define-inline (atomic-flag-clear! flag::atomic-flag* #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-flag-clear! flag (memory-order->int mo)))
      (bigloo-jvm (atomic-flag*-flag-clear flag (memory-order->int mo)))))


(define (make-atomic-box val)
   (cond-expand
      (bigloo-c ($srfi230-make-atomic-box val))
      (bigloo-jvm (atomic-box*-create val))))

(define (atomic-box? obj)
   (cond-expand
      (bigloo-c (atomic-box*? obj))
      (bigloo-jvm (atomic-box*-box? obj))))

(define-inline (atomic-box-ref box::atomic-box* #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-box-ref box (memory-order->int mo)))
      (bigloo-jvm (atomic-box*-box-ref box (memory-order->int mo)))))

(define-inline (atomic-box-set! box::atomic-box* val #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-box-set! box val (memory-order->int mo)))
      (bigloo-jvm (atomic-box*-box-set box val (memory-order->int mo)))))

(define-inline (atomic-box-swap! box::atomic-box* val #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-box-swap! box val (memory-order->int mo)))
      (bigloo-jvm (atomic-box*-box-swap box val (memory-order->int mo)))))

(define-inline (atomic-box-compare-and-swap! box::atomic-box* expected desired #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-box-compare-and-swap! box expected desired (memory-order->int mo)))
      (bigloo-jvm (atomic-box*-box-cas box expected desired (memory-order->int mo)))))


(define (make-atomic-fxbox val::long)
   (cond-expand
      (bigloo-c ($srfi230-make-atomic-fxbox val))
      (bigloo-jvm (atomic-fxbox*-create val))))

(define (atomic-fxbox? obj)
   (cond-expand
      (bigloo-c (atomic-fxbox*? obj))
      (bigloo-jvm (atomic-fxbox*-fxbox? obj))))

(define-inline (atomic-fxbox-ref fxbox::atomic-fxbox* #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-fxbox-ref fxbox (memory-order->int mo)))
      (bigloo-jvm (atomic-fxbox*-fxbox-ref fxbox (memory-order->int mo)))))

(define-inline (atomic-fxbox-set! fxbox::atomic-fxbox* val::long #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-fxbox-set! fxbox val (memory-order->int mo)))
      (bigloo-jvm (atomic-fxbox*-fxbox-set fxbox val (memory-order->int mo)))))

(define-inline (atomic-fxbox-swap! fxbox::atomic-fxbox* val::long #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-fxbox-swap! fxbox val (memory-order->int mo)))
      (bigloo-jvm (atomic-fxbox*-fxbox-swap fxbox val (memory-order->int mo)))))

(define-inline (atomic-fxbox-compare-and-swap! fxbox::atomic-fxbox* expected::long desired::long #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-fxbox-compare-and-swap! fxbox expected desired (memory-order->int mo)))
      (bigloo-jvm (atomic-fxbox*-fxbox-cas fxbox expected desired (memory-order->int mo)))))

(define-inline (atomic-fxbox+/fetch! fxbox::atomic-fxbox* val::long #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-fxbox-add-fetch! fxbox val (memory-order->int mo)))
      (bigloo-jvm (atomic-fxbox*-fxbox-add fxbox val (memory-order->int mo)))))

(define-inline (atomic-fxbox-/fetch! fxbox::atomic-fxbox* val::long #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-fxbox-sub-fetch! fxbox val (memory-order->int mo)))
      (bigloo-jvm (atomic-fxbox*-fxbox-sub fxbox val (memory-order->int mo)))))

(define-inline (atomic-fxbox-and/fetch! fxbox::atomic-fxbox* val::long #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-fxbox-and-fetch! fxbox val (memory-order->int mo)))
      (bigloo-jvm (atomic-fxbox*-fxbox-and fxbox val (memory-order->int mo)))))

(define-inline (atomic-fxbox-ior/fetch! fxbox::atomic-fxbox* val::long #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-fxbox-ior-fetch! fxbox val (memory-order->int mo)))
      (bigloo-jvm (atomic-fxbox*-fxbox-ior fxbox val (memory-order->int mo)))))

(define-inline (atomic-fxbox-xor/fetch! fxbox::atomic-fxbox* val::long #!optional (mo 'sequentially-consistent))
   (cond-expand
      (bigloo-c ($srfi230-atomic-fxbox-xor-fetch! fxbox val (memory-order->int mo)))
      (bigloo-jvm (atomic-fxbox*-fxbox-xor fxbox val (memory-order->int mo)))))


(define (make-atomic-pair v1 v2)
   (cond-expand
      (bigloo-c ($srfi230-make-atomic-pair v1 v2))
      (bigloo-jvm (atomic-pair*-create v1 v2))))

(define (atomic-pair? obj)
   (cond-expand
      (bigloo-c (atomic-pair*? obj))
      (bigloo-jvm (atomic-pair*-apair? obj))))

(define (atomic-pair-ref ap::atomic-pair* #!optional (mo 'sequentially-consistent))
   (let ((order (memory-order->int mo)))
      (cond-expand
         (bigloo-c ($srfi230-atomic-pair-ref ap order))
         (bigloo-jvm (atomic-pair*-pair-ref ap order)))))

(define (atomic-pair-set! ap::atomic-pair* v1 v2 #!optional (mo 'sequentially-consistent))
   (let ((order (memory-order->int mo)))
      (cond-expand
         (bigloo-c ($srfi230-atomic-pair-set! ap v1 v2 order))
         (bigloo-jvm (atomic-pair*-pair-set ap v1 v2 order)))))

(define (atomic-pair-swap! ap::atomic-pair* v1 v2 #!optional (mo 'sequentially-consistent))
   (let ((order (memory-order->int mo)))
      (cond-expand
         (bigloo-c ($srfi230-atomic-pair-swap! ap v1 v2 order))
         (bigloo-jvm (atomic-pair*-pair-swap ap v1 v2 order)))))

(define (atomic-pair-compare-and-swap! ap::atomic-pair* exp1 exp2 des1 des2 #!optional (mo 'sequentially-consistent))
   (let ((order (memory-order->int mo)))
      (cond-expand
         (bigloo-c ($srfi230-atomic-pair-cas! ap exp1 exp2 des1 des2 order))
         (bigloo-jvm (atomic-pair*-pair-cas ap exp1 exp2 des1 des2 order)))))


(define (atomic-fence #!optional (mo 'sequentially-consistent))
   (let ((order (memory-order->int mo)))
      (cond-expand
         (bigloo-c ($srfi230-atomic-fence order))
         (bigloo-jvm ($atomic-ops-do-fence order)))))
