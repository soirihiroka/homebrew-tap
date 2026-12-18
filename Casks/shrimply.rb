cask "shrimply" do
  arch arm: "arm64", intel: "x86_64"

  version "20261218040516,d07bcceb9990,0.2.1,tumbleweed"
  sha256 "1663d782cc5d3d62bba53fe1090873a5aad9cd49444f896f230c866e32dfd9c9"

  build_time, revision, app_version, channel = version.csv
  timestamp = "#{build_time[0, 8]}T#{build_time[8, 6]}Z"
  tag_prefix = channel || "dev"
  release_tag = "#{tag_prefix}-#{timestamp}-#{app_version}-#{revision}"
  url "https://github.com/soirihiroka/shrimply/releases/download/#{release_tag}/shrimply-macos-#{arch}.zip"
  name "Shrimply"
  desc "Video editor (Tumbleweed channel)"
  homepage "https://github.com/soirihiroka/shrimply"

  livecheck do
    url :url
    regex(/\Atumbleweed-(\d{8})T(\d{6})Z-(\d+\.\d+\.\d+)-([0-9a-f]{12})\z/i)
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"] || release["prerelease"]
        assets = release["assets"].filter_map { |asset| asset["name"] if asset["state"] == "uploaded" }
        next unless assets.include?("shrimply-macos-arm64.zip")
        legacy = release["tag_name"] == "tumbleweed-20261218T040516Z-0.2.1-d07bcceb9990"
        next unless legacy || assets.include?("shrimply-macos-x86_64.zip")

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
