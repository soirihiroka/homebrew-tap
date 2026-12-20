cask "shrimply-dev" do
  version "20261220051809,71998039a45b,0.3.1,dev"
  sha256 "65a28cd624fc9859a5febc7704e94a1ad1a4d6f42b67b2c99e7b2febec92b682"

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
