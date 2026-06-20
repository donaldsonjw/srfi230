#include "bgl_srfi230.h"

#define SRFI230_ALLOC(type) ((type *)GC_MALLOC(sizeof(type)))
#define SRFI230_ALLOC_ATOMIC(type) ((type *)GC_MALLOC_ATOMIC(sizeof(type)))

BGL_RUNTIME_DEF bgl_srfi230_atomic_flag_t *bgl_srfi230_make_atomic_flag() {
   bgl_srfi230_atomic_flag_t *f = SRFI230_ALLOC_ATOMIC(bgl_srfi230_atomic_flag_t);
   f->val = 0;
   return f;
}

BGL_RUNTIME_DEF bgl_srfi230_atomic_box_t *bgl_srfi230_make_atomic_box(obj_t initial) {
   bgl_srfi230_atomic_box_t *b = SRFI230_ALLOC(bgl_srfi230_atomic_box_t);
   b->val = initial;
   return b;
}

BGL_RUNTIME_DEF bgl_srfi230_atomic_fxbox_t *bgl_srfi230_make_atomic_fxbox(long initial) {
   bgl_srfi230_atomic_fxbox_t *b = SRFI230_ALLOC_ATOMIC(bgl_srfi230_atomic_fxbox_t);
   b->val = initial;
   return b;
}

#if defined(__x86_64__) || defined(_M_X64)

BGL_RUNTIME_DEF bgl_srfi230_atomic_pair_t *bgl_srfi230_make_atomic_pair(obj_t car, obj_t cdr) {
   bgl_srfi230_atomic_pair_t *p = SRFI230_ALLOC(bgl_srfi230_atomic_pair_t);
   p->data.pair.car = car;
   p->data.pair.cdr = cdr;
   return p;
}

BGL_RUNTIME_DEF void bgl_srfi230_atomic_pair_set(bgl_srfi230_atomic_pair_t *pair, obj_t car, obj_t cdr, int order) {
   bgl_srfi230_atomic_pair_data_t tmp;
   tmp.pair.car = car;
   tmp.pair.cdr = cdr;
   __atomic_store(&pair->data.whole, &tmp.whole, BGL_SRFI230_ORDER(order));
}

BGL_RUNTIME_DEF obj_t bgl_srfi230_atomic_pair_ref(bgl_srfi230_atomic_pair_t *pair, int order) {
   obj_t env = BGL_CURRENT_DYNAMIC_ENV();
   __int128 v;
   __atomic_load(&pair->data.whole, &v, BGL_SRFI230_ORDER(order));
   bgl_srfi230_atomic_pair_data_t tmp;
   tmp.whole = v;
   BGL_ENV_MVALUES_NUMBER_SET(env, 2);
   BGL_ENV_MVALUES_VAL_SET(env, 1, tmp.pair.cdr);
   return tmp.pair.car;
}

BGL_RUNTIME_DEF obj_t bgl_srfi230_atomic_pair_swap(bgl_srfi230_atomic_pair_t *pair, obj_t car, obj_t cdr, int order) {
   obj_t env = BGL_CURRENT_DYNAMIC_ENV();
   bgl_srfi230_atomic_pair_data_t new_val, old_val;
   new_val.pair.car = car;
   new_val.pair.cdr = cdr;
   __atomic_exchange(&pair->data.whole, &new_val.whole, &old_val.whole, BGL_SRFI230_ORDER(order));
   BGL_ENV_MVALUES_NUMBER_SET(env, 2);
   BGL_ENV_MVALUES_VAL_SET(env, 1, old_val.pair.cdr);
   return old_val.pair.car;
}

BGL_RUNTIME_DEF obj_t bgl_srfi230_atomic_pair_cas(bgl_srfi230_atomic_pair_t *pair, obj_t exp_car, obj_t exp_cdr, obj_t des_car, obj_t des_cdr, int order) {
   obj_t env = BGL_CURRENT_DYNAMIC_ENV();
   bgl_srfi230_atomic_pair_data_t exp, des;
   exp.pair.car = exp_car;
   exp.pair.cdr = exp_cdr;
   des.pair.car = des_car;
   des.pair.cdr = des_cdr;
   int mo = BGL_SRFI230_ORDER(order);
   __atomic_compare_exchange(&pair->data.whole, &exp.whole, &des.whole, 0, mo, mo);
   BGL_ENV_MVALUES_NUMBER_SET(env, 2);
   BGL_ENV_MVALUES_VAL_SET(env, 1, exp.pair.cdr);
   return exp.pair.car;
}

#else /* Spinlock fallback */

static inline void spinlock_acquire(int *lock) {
   while (__atomic_test_and_set(lock, __ATOMIC_ACQUIRE));
}

static inline void spinlock_release(int *lock) {
   __atomic_clear(lock, __ATOMIC_RELEASE);
}

BGL_RUNTIME_DEF bgl_srfi230_atomic_pair_t *bgl_srfi230_make_atomic_pair(obj_t car, obj_t cdr) {
   bgl_srfi230_atomic_pair_t *p = SRFI230_ALLOC(bgl_srfi230_atomic_pair_t);
   p->car = car;
   p->cdr = cdr;
   p->lock = 0;
   return p;
}

BGL_RUNTIME_DEF void bgl_srfi230_atomic_pair_set(bgl_srfi230_atomic_pair_t *pair, obj_t car, obj_t cdr, int order) {
   spinlock_acquire(&pair->lock);
   pair->car = car;
   pair->cdr = cdr;
   spinlock_release(&pair->lock);
}

BGL_RUNTIME_DEF obj_t bgl_srfi230_atomic_pair_ref(bgl_srfi230_atomic_pair_t *pair, int order) {
   obj_t env = BGL_CURRENT_DYNAMIC_ENV();
   spinlock_acquire(&pair->lock);
   obj_t car = pair->car, cdr = pair->cdr;
   spinlock_release(&pair->lock);
   BGL_ENV_MVALUES_NUMBER_SET(env, 2);
   BGL_ENV_MVALUES_VAL_SET(env, 1, cdr);
   return car;
}

BGL_RUNTIME_DEF obj_t bgl_srfi230_atomic_pair_swap(bgl_srfi230_atomic_pair_t *pair, obj_t car, obj_t cdr, int order) {
   obj_t env = BGL_CURRENT_DYNAMIC_ENV();
   spinlock_acquire(&pair->lock);
   obj_t old_car = pair->car, old_cdr = pair->cdr;
   pair->car = car;
   pair->cdr = cdr;
   spinlock_release(&pair->lock);
   BGL_ENV_MVALUES_NUMBER_SET(env, 2);
   BGL_ENV_MVALUES_VAL_SET(env, 1, old_cdr);
   return old_car;
}

BGL_RUNTIME_DEF obj_t bgl_srfi230_atomic_pair_cas(bgl_srfi230_atomic_pair_t *pair, obj_t exp_car, obj_t exp_cdr, obj_t des_car, obj_t des_cdr, int order) {
   obj_t env = BGL_CURRENT_DYNAMIC_ENV();
   spinlock_acquire(&pair->lock);
   obj_t act_car = pair->car, act_cdr = pair->cdr;
   if (act_car == exp_car && act_cdr == exp_cdr) {
      pair->car = des_car;
      pair->cdr = des_cdr;
   }
   spinlock_release(&pair->lock);
   BGL_ENV_MVALUES_NUMBER_SET(env, 2);
   BGL_ENV_MVALUES_VAL_SET(env, 1, act_cdr);
   return act_car;
}

#endif /* __x86_64__ */
