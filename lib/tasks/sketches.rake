# frozen_string_literal: true

require "net/http"
require "json"
require "base64"

SKETCH_PROMPTS_DOC = "docs/sketch_prompts.md"

# The STYLE block = the first fenced code block after the "## STYLE" heading in
# the prompts doc. Keeping it parsed (not hardcoded) means the doc stays the
# single source of truth for the look.
def sketches_style(doc)
  idx = doc.index(/^## STYLE/)
  raise "STYLE heading not found in #{SKETCH_PROMPTS_DOC}" unless idx

  block = doc[idx..].match(/```(.+?)```/m)
  raise "STYLE code block not found" unless block
  block[1].strip
end

# Parses the `| `slug` | scene |` table rows into {slug:, scene:} pairs. Header
# and separator rows are skipped by the slug-format guard.
def sketches_entries(doc)
  doc.lines.filter_map do |line|
    next unless line.strip.start_with?("|")

    cells = line.split("|").map(&:strip)
    next if cells.length < 3

    slug  = cells[1].delete("`").strip
    scene = cells[2]
    # Require alphanumeric slug segments so Markdown separator rows (|---|---|)
    # and the header row are skipped.
    next if scene.blank? || slug !~ /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/

    { slug: slug, scene: scene }
  end
end

def sketches_generate_image(prompt, model, key)
  uri = URI("https://generativelanguage.googleapis.com/v1beta/models/#{model}:generateContent?key=#{key}")
  req = Net::HTTP::Post.new(uri, "Content-Type" => "application/json")
  req.body = {
    contents: [ { parts: [ { text: prompt } ] } ],
    generationConfig: {
      responseModalities: %w[TEXT IMAGE],
      imageConfig: { aspectRatio: "16:9" }
    }
  }.to_json

  res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 120) { |http| http.request(req) }
  raise "HTTP #{res.code}: #{res.body.to_s[0, 300]}" unless res.code == "200"

  parts  = JSON.parse(res.body).dig("candidates", 0, "content", "parts") || []
  inline = parts.filter_map { |p| p["inlineData"] || p["inline_data"] }.first
  raise "no image in response: #{res.body.to_s[0, 200]}" unless inline

  mime = inline["mimeType"] || inline["mime_type"] || "image/png"
  [ Base64.decode64(inline["data"]), mime ]
end

namespace :sketches do
  desc "Generate guide sketches from docs/sketch_prompts.md into tmp/sketches/ (skips existing). " \
       "ENV: SKETCH_MODEL (default gemini-3.1-flash-image), SKETCH_LIMIT=N, SKETCH_ONLY=slug"
  task generate: :environment do
    key   = ENV.fetch("GOOGLE_API_KEY")
    model = ENV.fetch("SKETCH_MODEL", "gemini-3.1-flash-image")
    doc   = File.read(Rails.root.join(SKETCH_PROMPTS_DOC), encoding: "utf-8")

    style   = sketches_style(doc)
    entries = sketches_entries(doc)
    entries = entries.select { |e| e[:slug] == ENV["SKETCH_ONLY"] } if ENV["SKETCH_ONLY"]
    entries = entries.first(ENV["SKETCH_LIMIT"].to_i) if ENV["SKETCH_LIMIT"]

    out = Rails.root.join("tmp/sketches")
    FileUtils.mkdir_p(out)

    puts "Model: #{model} | Entries: #{entries.size} | Out: #{out}"
    done = skipped = failed = 0

    entries.each_with_index do |e, i|
      if Dir.glob(out.join("#{e[:slug]}.*")).any?
        skipped += 1
        print "s"; $stdout.flush
        next
      end

      begin
        bytes, mime = sketches_generate_image("#{style}\nScene: #{e[:scene]}", model, key)
        ext = mime.include?("jpeg") ? "jpg" : (mime.include?("png") ? "png" : "img")
        File.binwrite(out.join("#{e[:slug]}.#{ext}"), bytes)
        done += 1
        print "."; $stdout.flush
        sleep 2 unless i == entries.size - 1
      rescue => err
        failed += 1
        puts "\n  [FAIL] #{e[:slug]}: #{err.message}"
      end
    end

    puts ""
    puts "Done. Generated: #{done} | Skipped: #{skipped} | Failed: #{failed} | Files in #{out}"
  end
end

namespace :guides do
  desc "Attach tmp/sketches/<slug>.* images to matching guides as guide.image. " \
       "ENV: SKETCH_DIR (default tmp/sketches), FORCE=1 to replace existing images"
  task import_sketches: :environment do
    dir    = ENV.fetch("SKETCH_DIR", Rails.root.join("tmp/sketches").to_s)
    result = SketchImporter.call(dir: dir, force: ENV["FORCE"] == "1")

    puts "Dir: #{dir}"
    puts "Attached: #{result[:attached]} | " \
         "Skipped (already had image): #{result[:skipped]} | " \
         "No sketch file: #{result[:missing]}"
  end
end
