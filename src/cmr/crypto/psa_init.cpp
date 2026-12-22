#include "cmr/crypto/psa_init.h"

#include "psa/crypto.h"

namespace cmr {

bool crypto_init() {
  // psa_crypto_init() itself is idempotent; ESP-IDF has usually called it
  // already during start-up.
  return psa_crypto_init() == PSA_SUCCESS;
}

}  // namespace cmr
