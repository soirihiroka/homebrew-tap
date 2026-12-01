cask "shrimply" do
  version "20261130235439,aeee368a1e03"
  sha256 "1411ae82c255892335b441e32c9230b36ba515ec48a863d672ffb511773f0677"

  build_time, revision, app_version = version.csv
  legacy_tag = "prerelease-#{build_time[0, 8]}T#{build_time[8, 6]}Z-#{revision}"
  release_tag = app_version ? "dev-#{app_version}-(#{revision})" : legacy_tag
  url "https://github.com/soirihiroka/shrimply/releases/download/#{release_tag}/shrimply-macos-arm64.zip"
  name "Shrimply"
  desc "Video editor"
  homepage "https://github.com/soirihiroka/shrimply"

  livecheck do
    url :url
    regex(/\A(?:prerelease-(\d{8})T(\d{6})Z-([0-9a-f]{12})|dev-(\d+\.\d+\.\d+)-\(([0-9a-f]{7})\))\z/i)
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"]
        next unless release["assets"].any? do |asset|
          asset["name"] == "shrimply-macos-arm64.zip" && asset["state"] == "uploaded"
        end

        match = release["tag_name"].match(regex)
        next unless match
        next "#{match[1]}#{match[2]},#{match[3]}" if match[1]

        timestamp = Time.iso8601(release.fetch("published_at")).utc.strftime("%Y%m%d%H%M%S")
        "#{timestamp},#{match[5]},#{match[4]}"
      end
    end
  end

  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "Shrimply.app"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Shrimply.app"]
  end

  zap trash: [
    "~/Library/Application Support/Shrimply",
    "~/Library/Caches/Shrimply",
  ]
end
