#ifndef GLOS_IOS_COMPAT_H
#define GLOS_IOS_COMPAT_H

#include <stdlib.h>
#include <unistd.h>
#ifdef __cplusplus
#include <cstdlib>
#endif

/* iOS SDK marks process-spawning APIs unavailable; Praat never invokes them
 * in headless acoustic-analysis mode, so stub them out to return error (-1). */
#define system(cmd) ((void)(cmd), -1)
#define fork() ((pid_t)-1)
#define execvp(file, argv) ((void)(file), (void)(argv), -1)

#endif
