#!/usr/bin/env ruby
# Static checks for every lab manifest. Standard library only (Ruby 2.6+), so it runs on macOS and GitHub runners as is.
#   ruby scripts/check-manifests.rb
# Checks: parses as YAML; every document has apiVersion + kind (except volumeClaimTemplate fragments);
# Tekton kinds use tekton.dev/v1; no removed/deprecated kinds; every container image is pinned to a tag (no :latest);
# no hard-coded Docker Hub account in the pipeline runs.
require "yaml"

TEKTON_KINDS = %w[Task TaskRun Pipeline PipelineRun].freeze
REMOVED_KINDS = %w[PipelineResource ClusterTask Condition].freeze
errors = []
count = 0

def each_image(node, path = [], &blk)
  case node
  when Hash
    node.each do |k, v|
      if k == "image" && v.is_a?(String) then yield(v, (path + [k]).join("."))
      else each_image(v, path + [k.to_s], &blk) end
    end
  when Array then node.each_with_index { |v, i| each_image(v, path + [i.to_s], &blk) }
  end
end

files = Dir.glob("labs/**/*.{yaml,yml}").sort
abort "no manifests found (run from the repository root)" if files.empty?
files.each do |f|
  text = File.read(f)
  docs = text.split(/^---\s*$/).map(&:strip).reject { |d| d.empty? || d.lines.all? { |l| l.strip.empty? || l.strip.start_with?("#") } }
  docs.each_with_index do |raw, i|
    where = "#{f} (document #{i + 1})"
    begin
      doc = Psych.safe_load(raw)
    rescue Psych::Exception => e
      errors << "#{where}: YAML error: #{e.message}"
      next
    end
    count += 1
    unless doc.is_a?(Hash)
      errors << "#{where}: not a mapping"
      next
    end
    if File.basename(f) == "pvc-template.yaml"
      errors << "#{where}: volumeClaimTemplate fragment must have a top-level spec" unless doc["spec"].is_a?(Hash)
      next
    end
    kind, api = doc["kind"], doc["apiVersion"]
    errors << "#{where}: missing kind or apiVersion" if kind.nil? || api.nil?
    errors << "#{where}: #{kind} must use apiVersion tekton.dev/v1 (found #{api})" if TEKTON_KINDS.include?(kind) && api != "tekton.dev/v1"
    errors << "#{where}: #{kind} is removed or deprecated in Tekton; use current APIs" if REMOVED_KINDS.include?(kind)
    errors << "#{where}: uses #{api}; use tekton.dev/v1" if api.to_s =~ %r{tekton\.dev/v1(alpha|beta)}
    each_image(doc) do |img, path|
      next if img.start_with?("$(")                     # set from a param; the param's default is checked below
      errors << "#{where}: #{path} '#{img}' must be pinned to a tag" unless img =~ /:[\w][\w.\-]*$|@sha256:/
      errors << "#{where}: #{path} '#{img}' uses :latest" if img.end_with?(":latest")
    end
    (doc.dig("spec", "params") || []).each do |p|
      next unless p.is_a?(Hash) && p["name"].to_s.end_with?("image") && p["default"].is_a?(String)
      d = p["default"]
      errors << "#{where}: param #{p['name']} default '#{d}' must be pinned to a tag" unless d =~ /:[\w][\w.\-]*$/ && !d.end_with?(":latest")
    end
  end
end

run = YAML.safe_load(File.read("labs/16-building-and-testing-a-simple-application/pipelinerun-app-cicd.yaml"))
user = (run.dig("spec", "params") || []).find { |p| p["name"] == "registry-user" }
errors << "pipelinerun-app-cicd.yaml: registry-user must stay the REPLACE_WITH_DOCKERHUB_USER placeholder" unless user && user["value"] == "REPLACE_WITH_DOCKERHUB_USER"

if errors.empty?
  puts "✓ #{count} documents in #{files.size} files: valid YAML, tekton.dev/v1, pinned images, no hard-coded registry account"
else
  puts errors.map { |e| "✗ #{e}" }
  puts "#{errors.size} problem(s)"
  exit 1
end
