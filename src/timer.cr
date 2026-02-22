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
      @timerLength = 300.0
      @timerStarted = false
      @finishTime = Time.utc
      @timerText = ""
      @timerStopped = false
      @lastPlayed = Time.utc
      @timerTimeText = ""
    end
    def button(text : String, x : Int32, y : Int32, width : Int32, height : Int32)
      rect = Raylib::Rectangle.new
      rect.x = x
      rect.y = y
      rect.width = width
      rect.height = height
      return Raygui.button(rect, text)
    end
    def main
      @lastPlayed = Time.utc
      wave = gen_wave(10.0)
      Raylib.set_target_fps(60)
      #Raylib.set_window_state(Raylib::ConfigFlags::WindowResizable)
      Raylib.init_window(width: 265 , height: 115, title: "Timer")
      RAudio.init_audio_device
      sound = RAudio.load_sound_from_wave(wave)
      until Raylib.close_window?
        puts Raylib.get_screen_width
        puts Raylib.get_screen_height
        render
        if @timerStopped && Time.utc - @lastPlayed > 0.5.seconds
          RAudio.play_sound(sound)
          @lastPlayed = Time.utc
        end
        if Raylib.key_pressed?(Raylib::KeyboardKey::Space)
          if @timerStopped
            @timerStopped = false
          elsif @timerStarted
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
        if @timerLength <= 0
          @timerLength = 5.0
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
        if time > 60.seconds && time.seconds.remainder(60) > 10
          @timerText = "#{time.hours.to_s.rjust(2, '0')}:#{time.minutes.to_s.rjust(2, '0')}:#{time.seconds.remainder(60).to_s.rjust(2, '0')}"
        else
          @timerText = "0:#{time.seconds.to_s.rjust(2, '0')}:#{(time.milliseconds).to_s[0..1].rjust(2, '0')}"
        end
        timeLength = Time::Span.new(seconds: @timerLength.to_i)
        @timerTimeText = "#{timeLength.hours.to_s.rjust(2, '0')}:#{timeLength.minutes.to_s.rjust(2, '0')}:#{timeLength.seconds.to_s.rjust(2, '0')}"
      end
    end
    def render
      increaseMinuteButton = button("+1m", 190, 60, 60, 30)
      decreaseMinuteButton = button("-1m", 10, 60, 60, 30)
      increaseFiveMinuteButton = button("+5m", 130, 60, 60, 30)
      decreaseFiveMinuteButton = button("-5m", 70, 60, 60, 30)
      if increaseFiveMinuteButton == 1
        @timerLength += 300
      end
      if decreaseFiveMinuteButton == 1
        @timerLength -= 300
      end
      if increaseMinuteButton == 1
        @timerLength += 60
      end
      if decreaseMinuteButton == 1
        @timerLength -= 60
      end
      decreaseButton = button("-5s", 10, 30, 60, 30)
      if @timerStopped
        dismissButton = button("Dismiss", 70, 30, 120, 30)
      else
        stateButton = button(@timerStarted ? "Stop" : "Start", 70, 30, 120, 30)
      end
      increaseButton = button("+5s", 190, 30, 60, 30)
      if dismissButton == 1
        @timerStopped = false
      end
      if stateButton == 1
        if @timerStarted
          @timerStart = false
          @timerStarted = false
        else
          @timerStart = true
        end
      end
      if increaseButton == 1
        @timerLength += 5
      end
      if decreaseButton == 1
        @timerLength -= 5
      end
      Raylib.begin_drawing
      Raylib.clear_background(Raylib::WHITE)
      @elapsed = Time.utc
      if @timerStarted
        Raylib.draw_text("Elapsed: #{@timerText}", 10, 10, 20, Raylib::BLACK)
      else
        Raylib.draw_text("Timer Length: #{@timerTimeText}", 10, 10, 20, Raylib::BLACK)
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
