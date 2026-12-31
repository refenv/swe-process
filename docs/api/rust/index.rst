Rust
====

The crate links with the C library. Set the environment variable ``SWE_PROCESS_LIB_DIR``
to the directory of the library if it is not installed in a directory where the linker
finds it.

The module ``safe`` contains a safe function for each function of the C library. The
tool ``swe-process`` uses it:

.. literalinclude:: ../../../rust/src/main.rs
   :language: rust
