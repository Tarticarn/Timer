# TODO: Write documentation for `Timer`
require "raylib-cr"
require "raylib-cr/raygui"
require "raylib-cr/audio"
module Timer
  VERSION = "0.1.0"

  class App
    def initialize
      @elapsed = Time.utc
      @timerStart = false
      @timerLength = 10.0
      @timerStarted = false
      @finishTime = Time.utc
      @timerText = ""
      @timerStopped = false
    end
    def main
      lastPlayed = Time.utc
      wave = gen_wave(10.0)
      Raylib.set_target_fps(60)
      Raylib.set_window_state(Raylib::ConfigFlags::WindowResizable)
      Raylib.init_window(width: 800, height: 600, title: "Timer")
      RAudio.init_audio_device
      sound = RAudio.load_sound_from_wave(wave)
      until Raylib.close_window?
        render
        if @timerStopped && Time.utc - lastPlayed > 0.5.seconds
          RAudio.play_sound(sound)
          lastPlayed = Time.utc
        end
        if Raylib.key_pressed?(Raylib::KeyboardKey::Space)
          if @timerStarted
            @timerStart = false
            @timerStarted = false
          else
            @timerStart = true
          end
        end
        if Raylib.key_pressed?(Raylib::KeyboardKey::Right)
          @timerLength += 5
        end
        if Raylib.key_pressed?(Raylib::KeyboardKey::Left)
          @timerLength -= 5
        end
        if @timerStart && !@timerStarted
          @timerStarted = true
          @timerStart = false
          @elapsed = Time.utc
          @finishTime = Time.utc + @timerLength.seconds
        end
        if @finishTime - @elapsed < 0.seconds && @timerStarted
          puts "Time is up!"
          @timerStarted = false
          @timerStopped = true
        end
        time = @finishTime - @elapsed
        if time > 60.seconds
          @timerText = "#{time.minutes}:#{time.seconds.remainder(60)}"
        else
          @timerText = "0:#{time.seconds}:#{(time.milliseconds).to_s[0..1]}"
        end
      end
    end
    def render
      Raylib.begin_drawing
      Raylib.clear_background(Raylib::WHITE)
      @elapsed = Time.utc
      if @timerStarted
        Raylib.draw_text("Elapsed: #{@timerText}", 10, 10, 20, Raylib::BLACK)
      else
        Raylib.draw_text("Timer Length: #{@timerLength}", 10, 10, 20, Raylib::BLACK)
      end
      Raylib.end_drawing
    end
    def gen_wave(duratation : Float64)
      sample_rate = 44100
      duration = 0.2
      frequency = 880.0


      sample_count = (sample_rate * duration).to_i
      samples = Slice(Int16).new(sample_count)

      sample_count.times do |i|
        t = i.to_f / sample_rate
        value = Math.sin(2.0 * Math::PI * frequency * t)

        # fade out envelope (prevents click)
        envelope = 1.0 - (i.to_f / sample_count)
        samples[i] = (value * envelope * 32767).to_i16
      end

      wave = RAudio::Wave.new(
        frame_count: sample_count,
        sample_rate: sample_rate,
        sample_size: 16,
        channels: 1,
        data: samples.to_unsafe.as(Pointer(Void))
      )
    end
  end
end
