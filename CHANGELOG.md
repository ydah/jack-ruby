# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-03-06

### Added

- Complete FFI bindings for JACK Audio Connection Kit (JACK1 and JACK2)
- FFI type definitions, structs, and callback types (`Jack::FFI::Types`, `Jack::FFI::Structs`)
- Library detection for Linux, macOS, and Windows (`Jack::FFI::LibJack`)
- High-level `Jack::Client` with open/close/activate lifecycle management
- `Jack::AudioPort` for audio buffer read/write
- `Jack::MidiPort` for MIDI event read/write
- `Jack::Midi::Event` with message parsing helpers (note on/off, CC, pitch bend, etc.)
- `Jack::Transport` for transport control (start/stop/locate/query)
- `Jack::Session` for session management
- `Jack::RingBuffer` for lock-free inter-thread communication
- `Jack::Metadata` for JACK2 metadata API (optional)
- `Jack::CallbackManager` for GC-safe callback reference management
- Comprehensive error classes (`ClientOpenFailed`, `ConnectionFailed`, etc.)
- JACK1/JACK2 compatibility via `attach_optional` for version-specific APIs
- Example scripts for common use cases
