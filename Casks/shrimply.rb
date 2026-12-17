cask "shrimply" do
  version "20261217051335,cff30b075d04,0.2.1"
  sha256 "99f08eb351bc6bffa9ad2a22b841a18126d5821e3b159f466df4df08e74c4b51"

  build_time, revision, app_version, channel = version.csv
  timestamp = "#{build_time[0, 8]}T#{build_time[8, 6]}Z"
  tag_prefix = channel || "dev"
  release_tag = "#{tag_prefix}-#{timestamp}-#{app_version}-#{revision}"
  url "https://github.com/soirihiroka/shrimply/releases/download/#{release_tag}/shrimply-macos-arm64.zip"
  name "Shrimply"
  desc "Video editor (Tumbleweed channel)"
  homepage "https://github.com/soirihiroka/shrimply"

  livecheck do
    url :url
    regex(/\Atumbleweed-(\d{8})T(\d{6})Z-(\d+\.\d+\.\d+)-([0-9a-f]{12})\z/i)
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"] || release["prerelease"]
        next unless release["assets"].any? do |asset|
          asset["name"] == "shrimply-macos-arm64.zip" && asset["state"] == "uploaded"
        end

        match = release["tag_name"].match(regex)
        next unless match

        "#{match[1]}#{match[2]},#{match[4]},#{match[3]},tumbleweed"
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
