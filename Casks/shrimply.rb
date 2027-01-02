cask "shrimply" do
  version "20270101222040,0.3.6"
  sha256 "5e26d47fb2a286f4984d6e2b61c46845eb178dcb403e517e2d70e70fb584f3b1"

  url "https://github.com/soirihiroka/shrimply/releases/download/tumbleweed-#{version.csv.second}/shrimply-macos-arm64.zip"
  name "Shrimply"
  desc "Video editor (Tumbleweed channel)"
  homepage "https://github.com/soirihiroka/shrimply"

  livecheck do
    url :url
    regex(/\Atumbleweed-(\d+\.\d+\.\d+)\z/i)
    strategy :github_latest do |release, regex|
      match = release["tag_name"].match(regex)
      next unless match
      next unless release["assets"].any? do |asset|
        asset["name"] == "shrimply-macos-arm64.zip" && asset["state"] == "uploaded"
      end

      published = release["published_at"].delete("^0-9")
      "#{published},#{match[1]}"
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
