/* civetweb's public API cannot tell whether a client is still connected. This
 * unit compiles the unmodified source with that one question added. */
#include "civetweb.c"

#include "serve/civetweb_peer.h"

int zero_mg_peer_closed(const struct mg_connection *conn)
{
	struct mg_pollfd ready;
	char byte;
	int received;

	ready.fd = conn->client.sock;
	ready.events = POLLIN;
	ready.revents = 0;
	if (poll(&ready, 1, 0) <= 0) {
		return 0; /* nothing to read: still open */
	}
	received = (int)recv(conn->client.sock, &byte, 1, MSG_PEEK);
	if (received > 0) {
		return 0; /* unread input */
	}
	return (received == 0) || !ERROR_TRY_AGAIN(ERRNO);
}
