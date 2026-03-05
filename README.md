# Jack

Complete Ruby FFI bindings for the [JACK Audio Connection Kit](https://jackaudio.org/).

Provides full access to audio/MIDI I/O, transport control, session management, ring buffers, and metadata via FFI. Supports both JACK1 and JACK2.

## Installation

Install the gem and add to the application's Gemfile by executing:

```bash
bundle add jack-ruby
```

If bundler is not being used to manage dependencies, install the gem by executing:

```bash
gem install jack-ruby
```

**Prerequisite:** JACK must be installed on your system.

- **macOS:** `brew install jack`
- **Ubuntu/Debian:** `sudo apt-get install jackd2 libjack-jackd2-dev`
- **Fedora:** `sudo dnf install jack-audio-connection-kit-devel`

## Usage

### Audio Passthrough

```ruby
require "jack"

Jack::Client.open("passthrough") do |jack|
  input  = jack.register_audio_input("in")
  output = jack.register_audio_output("out")

  jack.on_process do |nframes|
    in_buf  = input.buffer_pointer(nframes)
    out_buf = output.buffer_pointer(nframes)
    out_buf.write_bytes(in_buf.read_bytes(nframes * 4))
    0
  end

  jack.activate

  capture  = jack.get_ports(flags: Jack::JackPortIsPhysical | Jack::JackPortIsOutput).first
  playback = jack.get_ports(flags: Jack::JackPortIsPhysical | Jack::JackPortIsInput).first
  jack.connect(capture, "passthrough:in") if capture
  jack.connect("passthrough:out", playback) if playback

  puts "Running... Press Ctrl-C to quit"
  sleep
end
```

### MIDI Monitor

```ruby
require "jack"

Jack::Client.open("midi_monitor") do |jack|
  midi_in = jack.register_midi_input("in")

  jack.on_process do |nframes|
    midi_in.read_all_events(nframes).each do |event|
      if event.note_on?
        puts "Note ON: ch=#{event.channel} note=#{event.note} vel=#{event.velocity}"
      elsif event.note_off?
        puts "Note OFF: ch=#{event.channel} note=#{event.note}"
      elsif event.control_change?
        puts "CC: ch=#{event.channel} cc=#{event.controller} val=#{event.cc_value}"
      end
    end
    0
  end

  jack.activate
  puts "MIDI Monitor running..."
  sleep
end
```

### Transport Control

```ruby
require "jack"

Jack::Client.open("transport_ctl") do |jack|
  transport = jack.transport

  jack.activate

  transport.locate(0)
  transport.start
  sleep 2

  pos = transport.query
  puts "Position: frame=#{pos[:frame]} rate=#{pos[:frame_rate]}"
  puts "State: #{transport.state}"

  transport.stop
end
```

See the `examples/` directory for more usage examples.

## API Overview

| Class | Description |
|---|---|
| `Jack::Client` | JACK client lifecycle, port management, callbacks |
| `Jack::AudioPort` | Audio buffer read/write |
| `Jack::MidiPort` | MIDI event read/write |
| `Jack::Midi::Event` | MIDI message parsing (note on/off, CC, pitch bend, etc.) |
| `Jack::Transport` | Transport control (start/stop/locate/query) |
| `Jack::Session` | Session management |
| `Jack::RingBuffer` | Lock-free ring buffer for inter-thread communication |
| `Jack::Metadata` | Metadata API (JACK2 only) |

## Environment Variables

- `JACK_LIB_PATH` — Override the default library search path for libjack

## Development

After checking out the repo, run `bundle install` to install dependencies. Then, run `bundle exec rake spec` to run the tests.

For integration tests (requires a running JACK server):

```bash
jackd -d dummy &
JACK_TEST=1 bundle exec rspec spec/integration/
```

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/ydah/jack.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
