# A local clone of https://github.com/DCMLab/bach_en_fr_suites, named by
# DCML_CORPUS: Bach's English and French Suites as TSV, with the annotators'
# Roman numerals. The corpus is CC BY-NC-SA 4.0, so none of it is committed
# here.
#
# MOVEMENTS are the sixteen in which no more than two notes ever sound.
module DCMLCorpus
  MOVEMENTS = %w[
    BWV807_07_Gigue BWV808_05_Gavotte_I BWV809_05_Menuett_I BWV810_05_Passepied_I
    BWV813_04_Air BWV813_05_Menuett BWV813_06_Gigue BWV814_05_Menuett
    BWV814_07_Gigue BWV815_05_Air BWV815_06_Menuett BWV816_05_Bourree
    BWV817_01_Allemande BWV817_05_Polonaise BWV817_06_Bourree BWV817_07_Gigue
  ].freeze
  NUMERAL = /\A([#b]*)([ivIV]+)\z/
  NUMERALS = %w[I II III IV V VI VII].freeze

  module_function

  def directory
    ENV["DCML_CORPUS"]
  end

  def movement(stem)
    @movements ||= {}
    @movements[stem] ||= Movement.new(stem)
  end

  # The movement as two voices, upper then lower, its last ending only.
  def flow(stem)
    movement(stem).flow
  end

  # The annotators' chords in order, each a Label at its position in the flow.
  def labels(stem)
    movement(stem).labels
  end

  # One Row for each beat the reader finds in the movement.
  def rows(stem, reader: HeadMusic::Analysis::HarmonyReader.new(flow(stem)))
    Comparison.new(stem, reader, labels(stem)).rows
  end

  def tally(rows)
    Comparison.tally(rows)
  end

  # Each row of a movement's notes, measures, or harmonies as a hash by column
  # name, since the columns differ from file to file.
  def table(kind, stem)
    lines = File.readlines(File.join(directory, kind, "#{stem}.#{kind}.tsv"), chomp: true, encoding: "UTF-8")
    header = lines.shift.split("\t")
    lines.map { |line| header.zip(line.split("\t", -1)).to_h }
  end

  # Lowercase is minor, and only the letters after the first are accidentals:
  # `b` is B minor and `Bb` B-flat major.
  def global_key(name)
    tonic = name[0].upcase + name[1..].gsub("b", "♭").gsub("#", "♯")
    HeadMusic::Rudiment::Key.get("#{tonic} #{(name[0] == name[0].downcase) ? :minor : :major}")
  end

  # The key on a degree of another, named as the corpus names local keys and
  # tonicized degrees: its case is the mode, and in minor III, VI, and VII
  # are the degrees of the natural scale.
  def key_on(numeral, key)
    accidentals, degree = NUMERAL.match(numeral).captures
    spelling = key.spellings[NUMERALS.index(degree.upcase)]
    number = spelling.pitch_class.to_i + accidentals.count("#") - accidentals.count("b")
    tonic = HeadMusic::Rudiment::Spelling.from_number_and_letter(number % 12, spelling.letter_name)
    HeadMusic::Rudiment::Key.get("#{tonic} #{(degree == degree.downcase) ? :minor : :major}")
  end
end

require_relative "dcml_corpus/movement"
require_relative "dcml_corpus/label"
require_relative "dcml_corpus/comparison"
