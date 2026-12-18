cask "shrimply-dev" do
  arch arm: "arm64", intel: "x86_64"

  version "20261218093429,6f213b1f81da,0.2.2,dev"
  sha256 arm:   "656037287a60b1ab3218f48e77def14fc51f0921c899b63a4021449e2d52ace8",
         intel: "d2a375e3a8b635ecf35b66c76320952be07ef221999b8d93f18724194d21fb68"

  build_time, revision, app_version, channel = version.csv
  timestamp = "#{build_time[0, 8]}T#{build_time[8, 6]}Z"
  release_tag = "dev-#{timestamp}-#{app_version}-#{revision}"
  asset = if channel == "dev"
    "shrimply-dev-macos-#{arch}.zip"
  else
    "shrimply-macos-#{arch}.zip"
  end
  url "https://github.com/soirihiroka/shrimply/releases/download/#{release_tag}/#{asset}"
  name "Shrimply Dev"
  desc "Video editor (Dev channel)"
  homepage "https://github.com/soirihiroka/shrimply"

  livecheck do
    url :url
    regex(/\Adev-(\d{8})T(\d{6})Z-(\d+\.\d+\.\d+)-([0-9a-f]{12})\z/i)
    strategy :github_releases do |json, regex|
      architectures = %w[arm64 x86_64]
      json.filter_map do |release|
        next if release["draft"]

        assets = release["assets"].filter_map { |asset| asset["name"] if asset["state"] == "uploaded" }
        next unless architectures.all? { |cpu| assets.include?("shrimply-dev-macos-#{cpu}.zip") }

        match = release["tag_name"].match(regex)
        next unless match

        "#{match[1]}#{match[2]},#{match[4]},#{match[3]},dev"
      end
    end
  end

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
