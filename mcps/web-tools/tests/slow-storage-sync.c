// Linux-only opt-in probe: delay syncs for job-load.mjs's private database.
#define _GNU_SOURCE
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/syscall.h>
#include <time.h>
#include <unistd.h>

static void delay_job_sync(int fd) {
    char descriptor[64], path[4096];
    snprintf(descriptor, sizeof descriptor, "/proc/self/fd/%d", fd);
    ssize_t length = readlink(descriptor, path, sizeof path - 1);
    if (length < 0) return;
    path[length] = '\0';
    if (!strstr(path, "/.zero-job-load-") || !strstr(path, "jobs.sqlite3")) return;
    const char *stall = getenv("ZERO_READINESS_STALL_MARKER");
    if (stall && access(stall, F_OK) != 0) return;
    const char *log = getenv("ZERO_READINESS_SYNC_LOG");
    if (log) {
        int out = open(log, O_WRONLY | O_CREAT | O_APPEND, 0600);
        if (out >= 0) { ssize_t written = write(out, ".", 1); (void)written; close(out); }
    }
    const struct timespec delay = stall
        ? (struct timespec){ .tv_sec = 15, .tv_nsec = 0 }
        : (struct timespec){ .tv_sec = 0, .tv_nsec = 50000000 };
    nanosleep(&delay, NULL);
}
int fsync(int fd) { delay_job_sync(fd); return (int)syscall(SYS_fsync, fd); }
int fdatasync(int fd) { delay_job_sync(fd); return (int)syscall(SYS_fdatasync, fd); }
