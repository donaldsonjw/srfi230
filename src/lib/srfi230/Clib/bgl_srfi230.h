#ifndef BGL_SRFI230_H
#define BGL_SRFI230_H

#include <bigloo.h>

/* Memory order mapping */
#define BGL_SRFI230_ORDER(o) \
   ((o) == 0 ? __ATOMIC_RELAXED : \
    (o) == 1 ? __ATOMIC_ACQUIRE : \
    (o) == 2 ? __ATOMIC_RELEASE : \
    (o) == 3 ? __ATOMIC_ACQ_REL : __ATOMIC_SEQ_CST)

/*  Data types  */

typedef struct { int val; } bgl_srfi230_atomic_flag_t;
typedef struct { obj_t val; } bgl_srfi230_atomic_box_t;
typedef struct { long val; } bgl_srfi230_atomic_fxbox_t;

#if defined(__x86_64__) || defined(_M_X64)
typedef union {
   struct { obj_t car; obj_t cdr; } pair;
   __int128 whole;
} __attribute__((aligned(16))) bgl_srfi230_atomic_pair_data_t;

/* Wrapper struct ensures GC_MALLOC returns a block whose layout
   places 'data' at a 16-byte aligned offset (required by cmpxchg16b).
   sizeof includes the alignment padding, so no manual alignment needed. */
typedef struct {
   bgl_srfi230_atomic_pair_data_t data __attribute__((aligned(16)));
} bgl_srfi230_atomic_pair_t;
#else
typedef struct {
   obj_t car;
   obj_t cdr;
   int lock;
} bgl_srfi230_atomic_pair_t;
#endif

/*  Atomic Flag macros  */

#define BGL_SRFI230_ATOMIC_FLAG_TEST_AND_SET(f, o) \
   ((bool_t)__atomic_test_and_set(&(f)->val, BGL_SRFI230_ORDER(o)))

#define BGL_SRFI230_ATOMIC_FLAG_CLEAR(f, o) \
   (__atomic_clear(&(f)->val, BGL_SRFI230_ORDER(o)), BUNSPEC)

/*  Atomic Box macros  */

#define BGL_SRFI230_ATOMIC_BOX_REF(b, o) \
   ({ obj_t __r; __atomic_load(&(b)->val, &__r, BGL_SRFI230_ORDER(o)); __r; })

#define BGL_SRFI230_ATOMIC_BOX_SET(b, v, o) \
   ({ obj_t __v = (v); __atomic_store(&(b)->val, &__v, BGL_SRFI230_ORDER(o)); BUNSPEC; })

#define BGL_SRFI230_ATOMIC_BOX_SWAP(b, v, o) \
   ({ obj_t __v = (v), __old; __atomic_exchange(&(b)->val, &__v, &__old, BGL_SRFI230_ORDER(o)); __old; })

#define BGL_SRFI230_ATOMIC_BOX_CAS(b, exp, des, o) \
   ({ obj_t __e = (exp), __d = (des); int __mo = BGL_SRFI230_ORDER(o); \
      __atomic_compare_exchange(&(b)->val, &__e, &__d, 0, __mo, __mo); __e; })

/*  Atomic Fxbox macros  */

#define BGL_SRFI230_ATOMIC_FXBOX_REF(b, o) \
   ({ long __r; __atomic_load(&(b)->val, &__r, BGL_SRFI230_ORDER(o)); __r; })

#define BGL_SRFI230_ATOMIC_FXBOX_SET(b, v, o) \
   ({ long __v = (v); __atomic_store(&(b)->val, &__v, BGL_SRFI230_ORDER(o)); BUNSPEC; })

#define BGL_SRFI230_ATOMIC_FXBOX_SWAP(b, v, o) \
   ({ long __v = (v), __old; __atomic_exchange(&(b)->val, &__v, &__old, BGL_SRFI230_ORDER(o)); __old; })

#define BGL_SRFI230_ATOMIC_FXBOX_CAS(b, exp, des, o) \
   ({ long __e = (exp), __d = (des); int __mo = BGL_SRFI230_ORDER(o); \
      __atomic_compare_exchange(&(b)->val, &__e, &__d, 0, __mo, __mo); __e; })

#define BGL_SRFI230_ATOMIC_FXBOX_ADD(b, v, o) \
   __atomic_fetch_add(&(b)->val, (v), BGL_SRFI230_ORDER(o))

#define BGL_SRFI230_ATOMIC_FXBOX_SUB(b, v, o) \
   __atomic_fetch_sub(&(b)->val, (v), BGL_SRFI230_ORDER(o))

#define BGL_SRFI230_ATOMIC_FXBOX_AND(b, v, o) \
   __atomic_fetch_and(&(b)->val, (v), BGL_SRFI230_ORDER(o))

#define BGL_SRFI230_ATOMIC_FXBOX_IOR(b, v, o) \
   __atomic_fetch_or(&(b)->val, (v), BGL_SRFI230_ORDER(o))

#define BGL_SRFI230_ATOMIC_FXBOX_XOR(b, v, o) \
   __atomic_fetch_xor(&(b)->val, (v), BGL_SRFI230_ORDER(o))

/*  Atomic Fence  */

#define BGL_SRFI230_ATOMIC_FENCE(o) \
   (__atomic_thread_fence(BGL_SRFI230_ORDER(o)), BUNSPEC)

/*  Functions (allocation + pair ops)  */

BGL_RUNTIME_DECL bgl_srfi230_atomic_flag_t *bgl_srfi230_make_atomic_flag();
BGL_RUNTIME_DECL bgl_srfi230_atomic_box_t *bgl_srfi230_make_atomic_box(obj_t initial);
BGL_RUNTIME_DECL bgl_srfi230_atomic_fxbox_t *bgl_srfi230_make_atomic_fxbox(long initial);
BGL_RUNTIME_DECL bgl_srfi230_atomic_pair_t *bgl_srfi230_make_atomic_pair(obj_t car, obj_t cdr);
BGL_RUNTIME_DECL void bgl_srfi230_atomic_pair_set(bgl_srfi230_atomic_pair_t *pair, obj_t car, obj_t cdr, int order);
BGL_RUNTIME_DECL obj_t bgl_srfi230_atomic_pair_ref(bgl_srfi230_atomic_pair_t *pair, int order);
BGL_RUNTIME_DECL obj_t bgl_srfi230_atomic_pair_swap(bgl_srfi230_atomic_pair_t *pair, obj_t car, obj_t cdr, int order);
BGL_RUNTIME_DECL obj_t bgl_srfi230_atomic_pair_cas(bgl_srfi230_atomic_pair_t *pair, obj_t exp_car, obj_t exp_cdr, obj_t des_car, obj_t des_cdr, int order);

#endif /* BGL_SRFI230_H */
