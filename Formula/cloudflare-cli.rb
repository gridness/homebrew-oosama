class CloudflareCli < Formula
  desc "Command-line interface for the Cloudflare API and Workers projects"
  homepage "https://developers.cloudflare.com/cf/"
  url "https://registry.npmjs.org/cf/-/cf-1.1.0.tgz"
  version "1.1.0"
  sha256 "c182ed45982e23f50ee88f0c75602b8a40d775a6b847f2b7c4f05fe78dc1e081"
  license any_of: ["MIT", "Apache-2.0"]

  disable! date: "2026-12-12", because: "was retired from this tap"

  depends_on "node@24"

  conflicts_with "cf", because: "both install a `cf` executable"
  conflicts_with "cloudfoundry-cli", because: "both install a `cf` executable"

  def install
    node_bin = Formula["node@24"].opt_bin
    ENV.prepend_path "PATH", node_bin
    system "npm", "install", *std_npm_args

    %w[cf cloudflare].each do |command|
      (bin/command).write_env_script libexec/"bin"/command, PATH: "#{node_bin}:$PATH"
    end
  end

  test do
    %w[cf cloudflare].each do |command|
      assert_equal version.to_s, shell_output("#{bin}/#{command} --version").strip
    end
  end
end
