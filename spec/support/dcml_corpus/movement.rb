module DCMLCorpus
  # One movement read from its notes, measures, and harmonies tables. Rows
  # are found by `mc`, the count of measures as encoded, never by `mn`. A bar
  # begins at each measure whose `mc_offset` is 0; a measure with an offset
  # continues the bar before it, except an opening pickup, which is bar 0
  # behind a rest. Of each group of endings only the last is kept.
  class Movement
    SUBTICKS = HeadMusic::Rudiment::Rhythm::SUBTICKS_PER_WHOLE
    Bar = Data.define(:mc, :number, :offset, :start, :length, :meter) do
      def finish = start + length
    end
    Sound = Struct.new(:onset, :length, :pitch) do
      def finish = onset + length

      def overlaps?(other) = onset < other.finish && other.onset < finish
    end

    attr_reader :stem

    def initialize(stem)
      @stem = stem
    end

    def flow
      @flow ||= HeadMusic::Content::Flow.new(name: stem, meter: bars.first.meter, key_signature: global_key.name).tap do |flow|
        bars.each_cons(2) { |bar, following| flow.change_meter(following.number, following.meter) if bar.meter != following.meter && following.offset.zero? }
        {"upper" => upper, "lower" => lower}.each { |role, sounds| fill(flow, flow.add_voice(role: role), sounds) }
      end
    end

    def labels
      @labels ||= harmonies.filter_map do |row|
        bar = bars_by_mc[row["mc"]]
        Label.new(row, position(flow, bar.start + row["mc_onset"].to_r)) if bar && !row["chord"].to_s.empty?
      end
    end

    def global_key
      DCMLCorpus.global_key(harmonies.first["globalkey"])
    end

    def bars
      @bars ||= begin
        time = kept_measures.first["mc_offset"].to_r
        number = time.zero? ? 0 : -1
        kept_measures.each_with_index.map do |row, index|
          offset = row["mc_offset"].to_r
          number += 1 if offset.zero? || index.zero?
          Bar.new(row["mc"], number, offset, time, row["act_dur"].to_r, row["timesig"]).tap { |bar| time = bar.finish }
        end
      end
    end

    # The tied chains of each voice, a rehomed note of another layer among them.
    def upper = voices.first

    def lower = voices.last

    private

    def harmonies
      @harmonies ||= DCMLCorpus.table("harmonies", stem)
    end

    def bars_by_mc
      @bars_by_mc ||= bars.to_h { |bar| [bar.mc, bar] }
    end

    def kept_measures
      @kept_measures ||= begin
        measures = DCMLCorpus.table("measures", stem)
        endings = measures.slice_when { |row, following| row["volta"].to_s.empty? || following["volta"].to_s.empty? }
        endings.flat_map do |group|
          last = group.map { |row| row["volta"].to_i }.max
          group.select { |row| row["volta"].to_i == last }
        end
      end
    end

    def voices
      @voices ||= begin
        layers = DCMLCorpus.table("notes", stem).group_by { |row| row.values_at("staff", "voice") }.transform_values { |rows| chains(rows) }
        upper = layers.delete(%w[1 1]) || []
        lower = layers.delete(%w[2 1]) || []
        layers.each_value { |sounds| sounds.each { |sound| home_of(sound, lower, upper) << sound } }
        [upper, lower].map { |sounds| sounds.sort_by(&:onset) }
      end
    end

    # A note of any other layer joins the lower voice where that is silent,
    # or else the upper.
    def home_of(sound, *candidates)
      candidates.find { |voice| voice.none? { |other| other.overlaps?(sound) } } ||
        raise("#{stem}: #{sound.pitch} at #{sound.onset} fits neither voice")
    end

    # A grace note has no duration and is left out. `tied` is 1 where a tie
    # begins, 0 where one passes through, and -1 where one ends.
    def chains(rows)
      open = {}
      rows.each_with_object([]) do |row, sounds|
        bar = bars_by_mc[row["mc"]]
        length = row["duration"].to_r
        next if bar.nil? || length.zero?

        onset = bar.start + row["mc_onset"].to_r
        held = open[row["midi"]]
        if %w[0 -1].include?(row["tied"]) && held && held.finish == onset
          held.length += length
        else
          sounds << Sound.new(onset, length, row["name"])
          open[row["midi"]] = sounds.last
        end
        open.delete(row["midi"]) unless %w[0 1].include?(row["tied"])
      end
    end

    # The tables hold no rests, so each silence is filled, bar by bar.
    def fill(flow, voice, sounds)
      cursor = Rational(0)
      sounds.each do |sound|
        raise "#{stem}: #{voice.role} overlaps at #{sound.onset}" if sound.onset < cursor

        rest(flow, voice, cursor, sound.onset)
        place(flow, voice, sound.onset, sound.length, sound.pitch)
        cursor = sound.finish
      end
      rest(flow, voice, cursor, bars.last.finish)
    end

    def rest(flow, voice, from, to)
      while from < to
        stop = [to, bar_at(from).finish].min
        place(flow, voice, from, stop - from, nil)
        from = stop
      end
    end

    def place(flow, voice, time, length, pitch)
      duration = HeadMusic::Notation::DottedDuration.rest_duration(length) || raise("#{stem}: no duration for #{length} at #{time}")
      voice.place(position(flow, time), duration, pitch)
    end

    def bar_at(time)
      bars.reverse_each.find { |bar| bar.start <= time } || bars.first
    end

    def position(flow, time)
      bar = bar_at(time)
      flow.position(bar.number, 1, 0).advance(subticks: ((time - bar.start + bar.offset) * SUBTICKS).round)
    end
  end
end
