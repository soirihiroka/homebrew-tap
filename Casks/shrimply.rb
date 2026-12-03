cask "shrimply" do
  version "20261203014847,57c392c2e6a7,0.2.0"
  sha256 "7a5dfa092290aebfd715e4c45b95cdcd6b50a4d5c2fc2b7d17660eee9be6ca29"

  build_time, revision, app_version = version.csv
  timestamp = "#{build_time[0, 8]}T#{build_time[8, 6]}Z"
  release_tag = "prerelease-#{timestamp}-#{revision}"
  release_tag = "dev-#{app_version}-(#{revision})" if app_version
  release_tag = "dev-#{timestamp}-#{app_version}-#{revision}" if app_version && revision.length == 12
  url "https://github.com/soirihiroka/shrimply/releases/download/#{release_tag}/shrimply-macos-arm64.zip"
  name "Shrimply"
  desc "Video editor"
  homepage "https://github.com/soirihiroka/shrimply"

  livecheck do
    url :url
    regex(/\A(?:
      (dev|prerelease)-(\d{8})T(\d{6})Z-(?:(\d+\.\d+\.\d+)-)?([0-9a-f]{12})
      |dev-(\d+\.\d+\.\d+)-\(([0-9a-f]{7})\)
    )\z/ix)
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"]
        next unless release["assets"].any? do |asset|
          asset["name"] == "shrimply-macos-arm64.zip" && asset["state"] == "uploaded"
        end

        match = release["tag_name"].match(regex)
        next unless match

        if match[1]
          next if (match[1] == "dev") != !match[4].nil?

          next ["#{match[2]}#{match[3]}", match[5], match[4]].compact.join(",")
        end

        timestamp = Time.iso8601(release.fetch("created_at")).utc.strftime("%Y%m%d%H%M%S")
        "#{timestamp},#{match[7]},#{match[6]}"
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
