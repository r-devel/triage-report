# Current TRIAGED bugs and patches from Triage Team

_Automatically generated from the R Bugzilla dump updated 2026-12-10._

## Changes in past month

| | Added | Removed |
|---|---:|---:|
| Triaged bugs | 4 | 0 |
| Additional team patches | 26 | 8 |

## Triaged bugs

_Dates show the most recent triager comment on the bug._
_Core developers in CC should not be assumed responsible for action._

### Major patches

* [Bug 18495](https://bugs.r-project.org/show_bug.cgi?id=18495) — Alternative algorithm for `which()` (2026-06-26, in CC: maechler)

### Minor patches

* [Bug 18258](https://bugs.r-project.org/show_bug.cgi?id=18258) — 'trace' only half-works for generated functions in packages (2025-09-02)
* [Bug 16135](https://bugs.r-project.org/show_bug.cgi?id=16135) — error in: convolve( 1:5, 1, type='filter') (2026-02-20, in CC: maechler)
* [Bug 19074](https://bugs.r-project.org/show_bug.cgi?id=19074) — parallel::makeCluster(<cluster>, type = "PSOCK") does not give an error (2026-05-19)
* [Bug 19163](https://bugs.r-project.org/show_bug.cgi?id=19163) — axis() throws error and plot() runs out of memory when repeated many times (> 1000 plots) (2026-09-12)
* [Bug 18911](https://bugs.r-project.org/show_bug.cgi?id=18911) — cleanup tcltk (2026-09-19)
* [Bug 19098](https://bugs.r-project.org/show_bug.cgi?id=19098) — Ctrl-D does not exit R console on Windows (2026-09-22, in CC: tierney)
* [Bug 19265](https://bugs.r-project.org/show_bug.cgi?id=19265) — Further harden `getRUser()`'s `ShellGetPersonalDirectory()` helper (2026-10-31)
* [Bug 19225](https://bugs.r-project.org/show_bug.cgi?id=19225) — as.list(<environment>) returns misaligned names/values (or an internal SET_VECTOR_ELT error) when an active binding modifies the environment (2026-11-13)
* [Bug 19325](https://bugs.r-project.org/show_bug.cgi?id=19325) — utils::winMenuAddItem crashes with a heap corruption error (2026-11-18)
* [Bug 17845](https://bugs.r-project.org/show_bug.cgi?id=17845) — change p.adjust method "bonferroni" to "Dunn-Bonferrroni" (2026-11-21)

### Recommended closures

* [Bug 19290](https://bugs.r-project.org/show_bug.cgi?id=19290) — Surprise old R versions for Windows now only located at https://cran-archive.r-project.org/bin/windows/base/old (2026-11-08)

### Needs more information

_None._

### Needs core developer discussion

* [Bug 17928](https://bugs.r-project.org/show_bug.cgi?id=17928) — NextMethod does not appear to dispatch to group generic methods from specific methods. (2026-04-08)
* [Bug 17702](https://bugs.r-project.org/show_bug.cgi?id=17702) — Assignment to data.frame column (`$<-` or `[[<-`) should convert POSIXlt to POSIXct (2026-04-13, in CC: turner)
* [Bug 17225](https://bugs.r-project.org/show_bug.cgi?id=17225) — Adding named element to nested element of recursive object does not add the name for pairlists, calls, and expressions. (2026-06-26, in CC: maechler, meyer)

## Additional Triage Team patches awaiting review

_Dates show when the patch was submitted._
_Core developers in CC should not be assumed responsible for action._

### P1

These patches address critical issues and require attention from R Core as soon as possible, ahead of other R project work.

_None._

### P2

These are the most important or urgent regular patches from the Triage Team and should be prioritised before others below.

#### Low-level

* [Bug 19313](https://bugs.r-project.org/show_bug.cgi?id=19313) — C stack checking silently disabled when stack limit > 100MB (FreeBSD default), causing segfaults (minor patch, 2026-11-13)

#### S4methods

* [Bug 19254](https://bugs.r-project.org/show_bug.cgi?id=19254) — Add fast paths for early exit from is() (major patch, 2026-10-26)
* [Bug 19257](https://bugs.r-project.org/show_bug.cgi?id=19257) — Pick S4 methods' internal environments' parents intentionally to avoid very large storage/startup costs (minor patch, 2026-10-27)
* [Bug 19411](https://bugs.r-project.org/show_bug.cgi?id=19411) — .Method not defined in S4 methods called by internal dispatch from a primitive (reg-tests-3.R fails with Matrix 1.7-7) (minor patch, 2026-12-10)

#### Windows GUI / Window specific

* [Bug 19198](https://bugs.r-project.org/show_bug.cgi?id=19198) — Rprof(NULL) on Windows closes the profile file and handles while the sampling thread may still be writing (major patch, 2026-10-01)

### P3

These Triage Team patches should be looked at next.

#### Accuracy

* [Bug 19277](https://bugs.r-project.org/show_bug.cgi?id=19277) — sample() without replacement draws zero-weight and least likely items with wrong probabilities (major patch, 2026-11-02)

#### I/O

* [Bug 19390](https://bugs.r-project.org/show_bug.cgi?id=19390) — makePSOCKcluster() stalls when its port is in use at 127.0.0.1 on macOS and Windows; proposed serverSocket(port, host =) (minor patch, 2026-11-30)
* [Bug 19392](https://bugs.r-project.org/show_bug.cgi?id=19392) — readBin() and readRDS() on a pipe() connection lose data and busy-wait on Windows (major patch, 2026-12-02)

#### Low-level

* [Bug 19051](https://bugs.r-project.org/show_bug.cgi?id=19051) — casts from double to R_xlen_t can trigger undefined behaviour (minor patch, 2026-04-14)
* [Bug 19119](https://bugs.r-project.org/show_bug.cgi?id=19119) — `writeChar()` on Windows counts supplementary characters twice (minor patch, 2026-08-03)
* [Bug 19158](https://bugs.r-project.org/show_bug.cgi?id=19158) — env.profile() reports a wrong number of chains; hashed environments count bindings and occupied chains inconsistently (minor patch, 2026-09-04)
* [Bug 19227](https://bugs.r-project.org/show_bug.cgi?id=19227) — Numeric ALTREP Elt/Get_region methods run with GC enabled: document that they must not allocate, or suspend GC (major patch, 2026-10-16)
* [Bug 19308](https://bugs.r-project.org/show_bug.cgi?id=19308) — JIT leaves a function uncompiled for good when another function with the same body is in the code cache (minor patch, 2026-11-12)
* [Bug 19311](https://bugs.r-project.org/show_bug.cgi?id=19311) — Byte-compiled reads of active bindings call the binding function twice (major patch, 2026-11-13)
* [Bug 19339](https://bugs.r-project.org/show_bug.cgi?id=19339) — toupper()/tolower() on Windows corrupt characters above U+FFFF after the first (utf8towcs4) (minor patch, 2026-11-18)
* [Bug 19356](https://bugs.r-project.org/show_bug.cgi?id=19356) — Keep wrapper sortedness/no-NA metadata on read-only data access, restoring fast is.unsorted() and anyNA() (as in R 4.6.1) (minor patch, 2026-11-21)
* [Bug 19367](https://bugs.r-project.org/show_bug.cgi?id=19367) — Avoid an out-of-bounds write in x[names] <- value past INT_MAX (minor patch, 2026-11-26)
* [Bug 19378](https://bugs.r-project.org/show_bug.cgi?id=19378) — Byte-compiled code gives a wrong result when evaluating a later operand rebinds a variable read by an earlier one (input requested, 2026-11-29)
* [Bug 19384](https://bugs.r-project.org/show_bug.cgi?id=19384) — setTimeLimit() limit reached during JIT compilation is discarded (minor patch, 2026-11-30)
* [Bug 19385](https://bugs.r-project.org/show_bug.cgi?id=19385) — Interrupt during JIT compilation leaves the JIT off for the rest of the session (minor patch, 2026-11-30)
* [Bug 19389](https://bugs.r-project.org/show_bug.cgi?id=19389) — Time limit reached during Sys.sleep() is not noticed on Unix-alikes (minor patch, 2026-11-30)

#### Misc

* [Bug 19410](https://bugs.r-project.org/show_bug.cgi?id=19410) — parse_Rd(permissive = TRUE) takes quadratic time in the number of unknown macros (minor patch, 2026-12-09)

#### S4methods

* [Bug 19244](https://bugs.r-project.org/show_bug.cgi?id=19244) — setRefClass(): avoidable costs in method processing and object creation; $methods(name = NULL) fails to remove a method (major patch, 2026-10-23)

#### Windows GUI / Window specific

* [Bug 19143](https://bugs.r-project.org/show_bug.cgi?id=19143) — `Sys.getlocale()` does not mark non-ASCII Windows locale names as UTF-8 (major patch, 2026-08-28)
* [Bug 19103](https://bugs.r-project.org/show_bug.cgi?id=19103) — choose.dir() returns NA without showing a dialog in Rterm/Rscript (minor patch, 2026-10-30)

### P4

These Triage Team patches can wait their turn.

#### I/O

* [Bug 19129](https://bugs.r-project.org/show_bug.cgi?id=19129) — Rf_EncodeString sometimes over-counts double quotes (minor patch, 2026-08-07)

#### Low-level

* [Bug 18353](https://bugs.r-project.org/show_bug.cgi?id=18353) — assigning to hashtab via $<- 'corrupts' table (minor patch, 2025-09-12)
* [Bug 19025](https://bugs.r-project.org/show_bug.cgi?id=19025) — Provide tool for manipulating order of objects on search path (major patch, 2026-03-23)
* [Bug 19026](https://bugs.r-project.org/show_bug.cgi?id=19026) — Proposal for embedding API managing debugger state (major patch, 2026-03-23)
* [Bug 19031](https://bugs.r-project.org/show_bug.cgi?id=19031) — patch: implement fast path for |, & in byte code evaluator (major patch, 2026-03-27)
* [Bug 19032](https://bugs.r-project.org/show_bug.cgi?id=19032) — SETVAR does not prime the smallcache binding cache (minor patch, 2026-03-27)
* [Bug 19024](https://bugs.r-project.org/show_bug.cgi?id=19024) — Add R_mapEnv as internal C helper for iterating over environment values (major patch, 2026-03-31, in CC: tierney)
* [Bug 19114](https://bugs.r-project.org/show_bug.cgi?id=19114) — poison free small-node data to catch use of collected objects (major patch, 2026-08-01)
* [Bug 19123](https://bugs.r-project.org/show_bug.cgi?id=19123) — Memory leak in `scan()` when a field fails type conversion (minor patch, 2026-08-04)
* [Bug 19157](https://bugs.r-project.org/show_bug.cgi?id=19157) — unserialize() leaks the CHARSXP read buffer when the stream errors mid-string (minor patch, 2026-09-03)
* [Bug 19209](https://bugs.r-project.org/show_bug.cgi?id=19209) — R_realloc(): resizable R_alloc()-style transient memory that preserves vmaxget() marks (major patch, 2026-10-09)
* [Bug 19314](https://bugs.r-project.org/show_bug.cgi?id=19314) — speed up integer and mixed integer/double arithmetic loops (major patch, 2026-11-13)

#### Mac GUI / Mac specific

* [Bug 19092](https://bugs.r-project.org/show_bug.cgi?id=19092) — `R CMD config --ldflags` is incomplete for `--enable-R-static-lib` on macOS (minor patch, 2026-06-23)

#### Wishlist

* [Bug 18039](https://bugs.r-project.org/show_bug.cgi?id=18039) — Wishlist: allow Sys.setenv() to accept named vector (minor patch, 2021-01-27)
* [Bug 19028](https://bugs.r-project.org/show_bug.cgi?id=19028) — Should object.size() be ALTREP aware? (input requested, 2026-03-24)
* [Bug 19030](https://bugs.r-project.org/show_bug.cgi?id=19030) — Enable constant folding of paste / paste0? (minor patch, 2026-03-26)
* [Bug 19042](https://bugs.r-project.org/show_bug.cgi?id=19042) — Provide getDLLVersion on all platforms? (minor patch, 2026-04-02)
* [Bug 19141](https://bugs.r-project.org/show_bug.cgi?id=19141) — `is.na()` and the `as.*()` coercions read their argument one element at a time (major patch, 2026-09-03)
* [Bug 19159](https://bugs.r-project.org/show_bug.cgi?id=19159) — hashed environments: grow the hash table at 0.75 bindings per chain, to prime sizes that suit the PJW hash (major patch, 2026-09-04)
* [Bug 19303](https://bugs.r-project.org/show_bug.cgi?id=19303) — Improve bcEval_loop() performance by intentionally spilling rarely-used variables (major patch, 2026-11-12)
* [Bug 19304](https://bugs.r-project.org/show_bug.cgi?id=19304) — Improve closure call performance by searching unhashed frames inline in GET_BINDING_CELL() (minor patch, 2026-11-12)
* [Bug 19309](https://bugs.r-project.org/show_bug.cgi?id=19309) — Improve closure call performance by matching untagged arguments by position in one pass (minor patch, 2026-11-12)
* [Bug 19316](https://bugs.r-project.org/show_bug.cgi?id=19316) — Improve closure call and string hashing performance: cheaper begincontext() and inline vmaxget()/vmaxset() within R (major patch, 2026-11-14)
* [Bug 19320](https://bugs.r-project.org/show_bug.cgi?id=19320) — Improve performance of internal generics on classed objects: look up the S3 method before setting up the dispatch (major patch, 2026-11-14)
* [Bug 19322](https://bugs.r-project.org/show_bug.cgi?id=19322) — Improve `$` and `[[` performance on lists: match names without translating each one (major patch, 2026-11-14)
* [Bug 19297](https://bugs.r-project.org/show_bug.cgi?id=19297) — C implementation of the byte code compiler, about 90x faster than compiler::cmpfun() (major patch, 2026-11-14)
* [Bug 19334](https://bugs.r-project.org/show_bug.cgi?id=19334) — Speed up named-argument matching by comparing symbols instead of strings (major patch, 2026-11-17)
* [Bug 19365](https://bugs.r-project.org/show_bug.cgi?id=19365) — Improve vectorized operator performance: x > 0.5 runs 1.6 to 3.1 times as fast (major patch, 2026-11-24)
* [Bug 19368](https://bugs.r-project.org/show_bug.cgi?id=19368) — Improve subassignment performance: x[i] <- y runs 1.2 to 1.4 times as fast (minor patch, 2026-11-26)
* [Bug 19405](https://bugs.r-project.org/show_bug.cgi?id=19405) — Remove the XDR library dependency; make save(version = 1) and load() of pre-1.4.0 files defunct (major patch, 2026-12-08)

### P5

These patches have not yet been prioritised.

#### Documentation

* [Bug 18705](https://bugs.r-project.org/show_bug.cgi?id=18705) — Document (lack of) include.only= behavior under "reattachment", and suggested workaround (minor patch, 2024-04-16)

#### Language

* [Bug 18583](https://bugs.r-project.org/show_bug.cgi?id=18583) — cbind.ts does not respect 'deparse.level' (minor patch, 2024-02-08, in CC: maechler)

#### Low-level

* [Bug 18096](https://bugs.r-project.org/show_bug.cgi?id=18096) — [patch] sort() did not return ALTREP for already increasing int vectors (minor patch, 2021-05-06)
* [Bug 18863](https://bugs.r-project.org/show_bug.cgi?id=18863) — Add source locations to parser warnings (minor patch, 2025-02-26)
* [Bug 19096](https://bugs.r-project.org/show_bug.cgi?id=19096) — Update handling of overflow in integer operations (major patch, 2026-06-30)
* [Bug 19125](https://bugs.r-project.org/show_bug.cgi?id=19125) — Integer arithmetic means '%z' for minute-level offsets is incorrect (minor patch, 2026-08-04)
* [Bug 19145](https://bugs.r-project.org/show_bug.cgi?id=19145) — MSan issue in context.c reading uninitialized state (minor patch, 2026-09-01)

#### Misc

* [Bug 18938](https://bugs.r-project.org/show_bug.cgi?id=18938) — seq.Date inconsistent on whether to= can be a string (minor patch, 2025-08-21)
* [Bug 18958](https://bugs.r-project.org/show_bug.cgi?id=18958) — 'methods_message' component of 'check_packages_used' internal class should be character(), not "", when empty (minor patch, 2025-10-16)

#### S4methods

* [Bug 19083](https://bugs.r-project.org/show_bug.cgi?id=19083) — setGeneric("f", \(x) { standardGeneric("x") }) makes generic with class 'nonstandardGenericFunction' (major patch, 2026-06-22, in CC: maechler)
* [Bug 19237](https://bugs.r-project.org/show_bug.cgi?id=19237) — .updateMethodsInTable for group generics inefficiently over-checks signatures (up and down groups) (minor patch, 2026-10-21)
* [Bug 19239](https://bugs.r-project.org/show_bug.cgi?id=19239) — Add fast paths for quadratic loop in .resetInheritedMethods (minor patch, 2026-10-21)
* [Bug 19248](https://bugs.r-project.org/show_bug.cgi?id=19248) — getClassDef(where=<character>) stopped working (minor patch, 2026-10-26)
* [Bug 19249](https://bugs.r-project.org/show_bug.cgi?id=19249) — Use getClassDef itself to avoid implicitly calling it twice isClass (minor patch, 2026-10-26)

#### Translations

* [Bug 18025](https://bugs.r-project.org/show_bug.cgi?id=18025) — xgettext/xngettext miss messages when supplied with qualified namespace (minor patch, 2021-01-04)
* [Bug 17819](https://bugs.r-project.org/show_bug.cgi?id=17819) — Translate untranslated char arrays in all library packages (minor patch, 2023-09-01, in CC: lawrence)
* [Bug 17957](https://bugs.r-project.org/show_bug.cgi?id=17957) — Missing translations of some messages (major patch, 2023-09-10, in CC: maechler)
* [Bug 18793](https://bugs.r-project.org/show_bug.cgi?id=18793) — checkPoFile() has a really strong assumption of no blank lines between msgid and msgstr entries (minor patch, 2024-09-09)
* [Bug 18091](https://bugs.r-project.org/show_bug.cgi?id=18091) — tools::xgettext fails on a wrapper of a gettextf (minor patch, 2024-09-14)

#### Wishlist

* [Bug 17676](https://bugs.r-project.org/show_bug.cgi?id=17676) — vcov.lm should calculate vcov more directly for efficiency (minor patch, 2019-12-17)
* [Bug 17778](https://bugs.r-project.org/show_bug.cgi?id=17778) — barplot should take user-supplied lwd (minor patch, 2020-05-01)
* [Bug 17918](https://bugs.r-project.org/show_bug.cgi?id=17918) — Improve debugcall and debugcallonce to support calls to funs via :: :::, patch included (minor patch, 2020-09-08)
* [Bug 18700](https://bugs.r-project.org/show_bug.cgi?id=18700) — Error passing improvements in 'parallel' (major patch, 2024-04-23)
* [Bug 18883](https://bugs.r-project.org/show_bug.cgi?id=18883) — Wish: resize the input width in Rterm.exe (minor patch, 2025-04-15)
* [Bug 19105](https://bugs.r-project.org/show_bug.cgi?id=19105) — Provide a traceback when crashing on Windows (major patch, 2026-07-19)

## About this report

This report is generated automatically from R Bugzilla data. Classifications of TRIAGED bugs and additional team patches are generated with assistance from generative AI and are intended to support, rather than replace, human review. Priorities for additional patches are based on Bugzilla Importance, assigned by triagers.

The code for this project has been developed with substantial assistance from generative AI. The maintainers review and test generated code before it is incorporated into the repository.

