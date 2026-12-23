cask "shrimply-dev" do
  version "20261223012420,25bc803eafb3,0.3.3,dev"
  sha256 "bb241d7b69fb1e567df7b10662ac6aec6a072656302a49120c71f9f3c7356d3f"

  build_time, revision, app_version, channel = version.csv
  timestamp = "#{build_time[0, 8]}T#{build_time[8, 6]}Z"
  release_tag = "dev-#{timestamp}-#{app_version}-#{revision}"
  asset = if channel == "dev"
    "shrimply-dev-macos-arm64.zip"
  else
    "shrimply-macos-arm64.zip"
  end
  url "https://github.com/soirihiroka/shrimply/releases/download/#{release_tag}/#{asset}"
  name "Shrimply Dev"
  desc "Video editor (Dev channel)"
  homepage "https://github.com/soirihiroka/shrimply"

  livecheck do
    url :url
    regex(/\Adev-(\d{8})T(\d{6})Z-(\d+\.\d+\.\d+)-([0-9a-f]{12})\z/i)
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"]
        next unless release["assets"].any? do |asset|
          asset["name"] == "shrimply-dev-macos-arm64.zip" && asset["state"] == "uploaded"
        end

        match = release["tag_name"].match(regex)
        next unless match

        "#{match[1]}#{match[2]},#{match[4]},#{match[3]},dev"
      end
    end
  end

  depends_on arch: :arm64
  depends_on macos: :sequoia

  if channel == "dev"
    app "Shrimply Dev.app"
  else
    app "Shrimply.app", target: "Shrimply Dev.app"
  end

  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Shrimply Dev.app"]
  end

  zap trash: [
    "~/Library/Application Support/Shrimply",
    "~/Library/Caches/Shrimply",
  ]
end
