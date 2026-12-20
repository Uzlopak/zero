#define _GNU_SOURCE
#include <dlfcn.h>
#include <netdb.h>
#include <string.h>

/* All fixture providers are numeric loopback. Prevent fixture page names from
   causing external DNS traffic; both implementations receive the same error. */
int getaddrinfo(const char *node, const char *service, const struct addrinfo *hints, struct addrinfo **result) {
    if (node && strcmp(node, "127.0.0.1") != 0 && strcmp(node, "::1") != 0)
        return EAI_NONAME;
    int (*next)(const char *, const char *, const struct addrinfo *, struct addrinfo **);
    *(void **)(&next) = dlsym(RTLD_NEXT, "getaddrinfo");
    return next(node, service, hints, result);
}
