#!/usr/bin/env ruby
# frozen_string_literal: true

require "json"

root = File.expand_path("../public/xmas2026", __dir__)
html = File.read(File.join(root, "index.html"))
videos = JSON.parse(File.read(File.join(root, "videos.json")))
ids = videos.map { |video| video.fetch("id") }
abort "Invalid Christmas channel list" unless ids.uniq.size == 3631 && ids.size == 3631

url = "https://www.danielpfurtscheller.com/xmas2026/"
abort "Wrong Christmas card URL" unless html.include?(%(<link rel="canonical" href="#{url}">))
abort "Wrong Christmas card preview" unless html.include?(%(property="og:image" content="#{url}media/vorschau.jpg"))
abort "Missing local channel list" unless html.include?("fetch('/xmas2026/videos.json'")

%w[winter-start winter graphit-start graphit spruce licht rotkehlchen schneehase reh jungreh rotfuchs]
  .map { |name| "#{name}.webp" }.push("vorschau.jpg").each do |image|
  abort "Missing Christmas image #{image}" unless File.size?(File.join(root, "media", image))
end

channels = %w[de en].map do |lang|
  section = html.match(/<section lang="#{lang}"[^>]*>(.*?)<\/section>/m)
  abort "Missing #{lang} letter" unless section
  section[1].scan(/href="#(\d{4})"/).flatten.map(&:to_i)
end
abort "Inconsistent Christmas letter links" unless channels.first == channels.last &&
  channels.first.uniq.size == 23 && channels.first.all? { |n| n.between?(1, ids.size) }

{ 358 => "l7Dgt9dM7L0", 829 => "Im-rRMDqUag" }.each do |channel, id|
  abort "Wrong Christmas favourite on channel #{channel}" unless channels.first.include?(channel) && ids[channel - 1] == id
end

puts "Christmas card check passed (#{ids.size} channels, both letters)."
