/*
 * Deliberately flawed C, used as the tutorial's analysis target.
 *
 * Every function here contains a defect that Joern can find. They are the
 * classic teaching cases for static analysis: unbounded copies, tainted data
 * reaching a command interpreter, and a missing bounds check.
 *
 * This code exists to be analysed. Do not build it and do not copy it.
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define MAX_NAME 32

/* --- 1. Unbounded copy into a fixed buffer -------------------------------
 * strcpy does not respect the size of `buf`. A long `name` overflows it.
 */
void greet(char *name) {
    char buf[MAX_NAME];
    strcpy(buf, name);
    printf("Hello, %s\n", buf);
}

/* --- 2. Tainted input reaching a command interpreter ---------------------
 * `host` flows from argv, through a formatted string, into system().
 * This is the flow that section 08 tracks end to end.
 */
void ping_host(char *host) {
    char cmd[128];
    sprintf(cmd, "ping -c 1 %s", host);
    system(cmd);
}

/* --- 3. Missing bounds check --------------------------------------------
 * `index` is used without validating it against the array length.
 */
int read_entry(int *table, int len, int index) {
    return table[index];
}

/* --- 4. A safe counterpart, for contrast --------------------------------
 * Bounds are checked, and the copy is length-limited. Queries that flag
 * only the unsafe functions should skip this one.
 */
int read_entry_checked(int *table, int len, int index) {
    if (index < 0 || index >= len) {
        return -1;
    }
    return table[index];
}

void greet_safe(char *name) {
    char buf[MAX_NAME];
    strncpy(buf, name, sizeof(buf) - 1);
    buf[sizeof(buf) - 1] = '\0';
    printf("Hello, %s\n", buf);
}

/* --- 5. A sanitiser, used in section 09 on custom semantics -------------- */
char *sanitize(char *input) {
    static char clean[128];
    size_t i, j = 0;
    for (i = 0; input[i] != '\0' && j < sizeof(clean) - 1; i++) {
        if ((input[i] >= 'a' && input[i] <= 'z') ||
            (input[i] >= 'A' && input[i] <= 'Z') ||
            (input[i] >= '0' && input[i] <= '9') || input[i] == '.') {
            clean[j++] = input[i];
        }
    }
    clean[j] = '\0';
    return clean;
}

void ping_host_safe(char *host) {
    char cmd[128];
    char *clean = sanitize(host);
    snprintf(cmd, sizeof(cmd), "ping -c 1 %s", clean);
    system(cmd);
}

int main(int argc, char **argv) {
    int table[8] = {0, 1, 2, 3, 4, 5, 6, 7};

    if (argc > 1) {
        greet(argv[1]);        /* tainted -> strcpy  */
        ping_host(argv[1]);    /* tainted -> system  */
    }
    if (argc > 2) {
        int idx = atoi(argv[2]);
        printf("%d\n", read_entry(table, 8, idx));
    }
    return 0;
}
