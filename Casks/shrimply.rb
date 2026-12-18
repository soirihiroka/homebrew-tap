cask "shrimply" do
  arch arm: "arm64", intel: "x86_64"

  version "20261218040516,d07bcceb9990,0.2.1,tumbleweed"
  sha256 "1663d782cc5d3d62bba53fe1090873a5aad9cd49444f896f230c866e32dfd9c9"

  build_time, identifier, app_version, channel = version.csv
  release_tag = if app_version
    timestamp = "#{build_time[0, 8]}T#{build_time[8, 6]}Z"
    "#{channel || "dev"}-#{timestamp}-#{app_version}-#{identifier}"
  else
    "tumbleweed-#{identifier}"
  end
  url "https://github.com/soirihiroka/shrimply/releases/download/#{release_tag}/shrimply-macos-#{arch}.zip"
  name "Shrimply"
  desc "Video editor (Tumbleweed channel)"
  homepage "https://github.com/soirihiroka/shrimply"

  livecheck do
    url :url
    regex(/\Atumbleweed-(?:(\d{8})T(\d{6})Z-(\d+\.\d+\.\d+)-([0-9a-f]{12})|(\d+\.\d+\.\d+))\z/i)
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"] || release["prerelease"]

        assets = release["assets"].filter_map { |asset| asset["name"] if asset["state"] == "uploaded" }
        legacy = release["tag_name"] == "tumbleweed-20261218T040516Z-0.2.1-d07bcceb9990"
        next unless assets.include?("shrimply-macos-arm64.zip")
        next if !legacy && !assets.include?("shrimply-macos-x86_64.zip")

        match = release["tag_name"].match(regex)
        next unless match

        next "#{match[1]}#{match[2]},#{match[4]},#{match[3]},tumbleweed" if match[1]

        published = Time.iso8601(release.fetch("published_at")).utc.strftime("%Y%m%d%H%M%S")
        "#{published},#{match[5]}"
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
