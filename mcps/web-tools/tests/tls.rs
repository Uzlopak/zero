use std::{io::BufReader, sync::Arc, time::Duration};
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::TcpListener,
};
use tokio_rustls::{
    TlsAcceptor,
    rustls::{self, ServerConfig},
};

// The test-only resolver connects to loopback to exercise TLS deterministically.
// PublicClient separately rejects loopback, as verified by its connector tests.
#[tokio::test]
async fn connector_keeps_the_url_hostname_for_sni_and_certificate_verification() {
    let _ = rustls::crypto::ring::default_provider().install_default();
    let cert = include_bytes!("fixtures/tls/server.pem");
    let key = include_bytes!("fixtures/tls/server-key.pem");
    let certs = rustls_pemfile::certs(&mut BufReader::new(&cert[..]))
        .collect::<Result<Vec<_>, _>>()
        .unwrap();
    let key = rustls_pemfile::private_key(&mut BufReader::new(&key[..]))
        .unwrap()
        .unwrap();
    let config = ServerConfig::builder()
        .with_no_client_auth()
        .with_single_cert(certs, key)
        .unwrap();
    let acceptor = TlsAcceptor::from(Arc::new(config));
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        let (socket, _) = listener.accept().await.unwrap();
        let mut socket = acceptor.accept(socket).await.unwrap();
        assert_eq!(socket.get_ref().1.server_name(), Some("public.test"));
        let mut bytes = [0; 2048];
        let count = socket.read(&mut bytes).await.unwrap();
        let request = String::from_utf8_lossy(&bytes[..count]);
        assert!(request.contains(&format!("host: public.test:{}", address.port())));
        socket
            .write_all(b"HTTP/1.1 200 OK\r\nContent-Length: 2\r\nConnection: close\r\n\r\nOK")
            .await
            .unwrap();
        let (socket, _) = listener.accept().await.unwrap();
        assert!(acceptor.accept(socket).await.is_err());
    });
    let ca = reqwest::Certificate::from_pem(include_bytes!("fixtures/tls/ca.pem")).unwrap();
    let client = reqwest::Client::builder()
        .no_proxy()
        .timeout(Duration::from_secs(2))
        .add_root_certificate(ca)
        .resolve("public.test", address)
        .resolve("wrong.test", address)
        .build()
        .unwrap();
    assert_eq!(
        client
            .get(format!("https://public.test:{}/", address.port()))
            .send()
            .await
            .unwrap()
            .text()
            .await
            .unwrap(),
        "OK"
    );
    assert!(
        client
            .get(format!("https://wrong.test:{}/", address.port()))
            .send()
            .await
            .is_err()
    );
    server.await.unwrap();
}
