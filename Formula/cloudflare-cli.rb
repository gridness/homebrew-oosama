class CloudflareCli < Formula
  desc "Command-line interface for the Cloudflare API and Workers projects"
  homepage "https://developers.cloudflare.com/cf/"
  url "https://registry.npmjs.org/cf/-/cf-1.0.0-rc.7.tgz"
  version "1.0.0-rc.7"
  sha256 "c052b64b907bc9c9de7fb7a8601da66be0ced6d7013a506473b74a0bd5ef59f5"
  license any_of: ["MIT", "Apache-2.0"]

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
