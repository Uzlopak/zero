#ifndef ZERO_CIVETWEB_PEER_H
#define ZERO_CIVETWEB_PEER_H

struct mg_connection;

#ifdef __cplusplus
extern "C" {
#endif
/* Nonzero once the client has closed its connection. Does not block or consume
 * input. A client that only shuts down its sending side counts as closed. */
int zero_mg_peer_closed(const struct mg_connection *conn);
#ifdef __cplusplus
}
#endif
#endif
