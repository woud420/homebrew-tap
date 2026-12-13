# frozen_string_literal: true

require "digest"
require "json"
require "open3"
require "rubygems/version"
require "tmpdir"

REPO = "woud420/code-review-graph"
FORMULA = "Formula/code-review-graph.rb"
ARCHIVES = %w[code-review-graph-macOS-ARM64.tar.gz code-review-graph-Linux-X64.tar.gz].freeze

def newest_release
  pages, status = Open3.capture2("gh", "api", "--paginate", "--slurp", "repos/#{REPO}/releases?per_page=100")
  abort "Cannot read releases" unless status.success?

  JSON.parse(pages).flatten(1).reject { |entry| entry["draft"] || entry["prerelease"] }
      .select { |entry| entry.fetch("tag_name").match?(/\Anative-v\d+(?:\.\d+){3}\z/) }
      .max_by { |entry| Gem::Version.new(entry["tag_name"].delete_prefix("native-v")) }
end

def release_hashes(release)
  (ARCHIVES + ["SHA256SUMS"]).to_h do |name|
    asset = release.fetch("assets").find { |a| a["name"] == name }
    hash = asset && asset["digest"].to_s[/\Asha256:([a-f0-9]{64})\z/, 1]
    abort "Missing release asset or digest for #{name}" unless hash

    [name, hash]
  end
end

def verify_downloads(tag, hashes)
  Dir.mktmpdir do |dir|
    patterns = hashes.keys.flat_map { |name| ["--pattern", name] }
    system("gh", "release", "download", tag, "--repo", REPO, "--dir", dir, *patterns, exception: true)
    hashes.each do |name, hash|
      actual = Digest::SHA256.file(File.join(dir, name)).hexdigest
      abort "GitHub digest mismatch for #{name}" unless actual == hash
    end
    manifest = File.readlines(File.join(dir, "SHA256SUMS"), chomp: true)
    expected = ARCHIVES.map { |name| "#{hashes.fetch(name)}  #{name}" }
    abort "Release checksums do not match the archives" unless manifest.sort == expected.sort
  end
end

original = File.read(FORMULA)
current = original[/^  version "(\d+(?:\.\d+){3})"$/, 1] or abort "Missing native formula version"
release = newest_release or abort "No stable native releases"
version = release.fetch("tag_name").delete_prefix("native-v")
if Gem::Version.new(version) < Gem::Version.new(current)
  puts "Ignoring an older release, keeping code-review-graph #{current}"
  exit
end

hashes = release_hashes(release)
formula = original.sub(%Q(  version "#{current}"), %Q(  version "#{version}"))
ARCHIVES.each do |name|
  url = "https://github.com/#{REPO}/releases/download/native-v#{current}/#{name}"
  stanza = /url "#{Regexp.escape(url)}"\n +sha256 "[a-f0-9]{64}"/
  abort "Expected one URL and hash for #{name}" unless formula.scan(stanza).one?

  formula.sub!(stanza) { |pair| pair.sub(current, version).sub(/[a-f0-9]{64}/, hashes.fetch(name)) }
end
if version == current
  abort "Archive checksums changed for existing version #{version}" unless formula == original

  puts "Both release digests match code-review-graph #{current}"
  exit
end

verify_downloads(release.fetch("tag_name"), hashes)
File.write(FORMULA, formula)
if ENV["GITHUB_OUTPUT"]
  File.open(ENV["GITHUB_OUTPUT"], "a") do |output|
    output.puts "version=#{version}", "formula<<END_FORMULA", formula, "END_FORMULA"
  end
end
puts "Updated code-review-graph #{current} to #{version}"
