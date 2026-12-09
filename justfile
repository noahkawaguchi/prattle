####################################################################################################
# Config
####################################################################################################

# Both server and client use `BIND_ADDR` if present
set dotenv-load

everything-flags := '--workspace --all-targets'

####################################################################################################
# Running the project
####################################################################################################

# Connect to the server as a client (default recipe)
connect:
    cargo run --package prattle-client

# Run the server
[continue]
serve:
    cargo run --package prattle-server

####################################################################################################
# Testing and quality
####################################################################################################

# Run tests, lints, format checking, and spell checking to match CI
all-checks: (test '--quiet') lint fmt-check spell-check

# Certificate files are removed after each test run to avoid confusion because tests generate them
# in the `server` subdirectory, while running the server generates them in the project root.
[doc('Run all tests in the workspace')]
test *ARGS:
    cargo test {{ everything-flags }} {{ ARGS }}
    rm -f server/server.crt server/server.key

# Lint with Clippy, ast-grep, and Tombi (warnings as errors)
lint:
    CARGO_BUILD_WARNINGS=deny cargo clippy {{ everything-flags }}
    ast-grep test && ast-grep scan --error
    tombi lint --error-on-warnings

# Check formatting with rustfmt and Tombi
fmt-check:
    RUSTUP_TOOLCHAIN=nightly cargo fmt --all --check && echo 'Formatting check passed'
    tombi format --error-on-warnings --check --diff

# Apply formatting changes with rustfmt and Tombi
fmt:
    RUSTUP_TOOLCHAIN=nightly cargo fmt --all
    tombi format --diff

# Check spelling with Codebook
spell-check:
    git ls-files -z | xargs -0 codebook-lsp lint
