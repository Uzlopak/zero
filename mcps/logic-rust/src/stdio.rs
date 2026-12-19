use std::{
    io,
    pin::Pin,
    task::{Context, Poll},
};
use tokio::io::{AsyncRead, ReadBuf, Stdin};
use tokio_util::sync::CancellationToken;

pub struct Input {
    reader: Stdin,
    shutdown: CancellationToken,
}
impl Input {
    pub fn new(shutdown: CancellationToken) -> Self {
        Self {
            reader: tokio::io::stdin(),
            shutdown,
        }
    }
}
impl AsyncRead for Input {
    fn poll_read(
        mut self: Pin<&mut Self>,
        cx: &mut Context<'_>,
        buf: &mut ReadBuf<'_>,
    ) -> Poll<io::Result<()>> {
        let before = buf.filled().len();
        let has_space = buf.remaining() != 0;
        let result = Pin::new(&mut self.reader).poll_read(cx, buf);
        if matches!(&result, Poll::Ready(Ok(()))) && has_space && buf.filled().len() == before {
            self.shutdown.cancel();
        }
        result
    }
}
