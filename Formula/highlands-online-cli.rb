require "shellwords"

class HighlandsOnlineCli < Formula
  desc "Manage Highlands Online accounts, flags, items and game releases"
  homepage "https://github.com/gridness/highlands-online"
  url "https://github.com/gridness/highlands-online.git",
      using:    :git,
      tag:      "hlo-v0.1.6",
      revision: "a3c1bbf0192b42eba646a06758d02dcf926ff9c6"
  version "0.1.6"

  disable! date: "2026-12-02", because: "was retired when DTR releases moved to GitHub Actions"

  depends_on "node@24"

  def install
    libexec.install "cli/package.json", "cli/src"
    bin.mkpath
    (bin/"hlo").write <<~SH
      #!/bin/sh
      exec "#{formula_opt_bin("node@24")}/node" "#{libexec}/src/main.ts" "$@"
    SH
    install_completions
  end

  def install_completions
    # Use the pinned CLI's command registry so the completions match the installed release.
    help = JSON.parse(Utils.safe_popen_read("/bin/sh", bin/"hlo", "help", "--json", "--no-input"))
    commands = help.fetch("commands")
    globals = help.fetch("globalOptions").keys
    global_flags = globals.map { |option| option.split.first } - ["--version"]
    value_flags = (globals + commands.map { |entry| entry.fetch("usage") })
                  .flat_map { |usage| usage.scan(/(--[a-z0-9-]+) </).flatten }.uniq
    children = Hash.new { |paths, path| paths[path] = [] }
    flags = { "" => global_flags + ["--version"] }
    commands.each do |entry|
      path = entry.fetch("path")
      words = path.split
      words.each_with_index do |word, index|
        children[words.take(index).join(" ")] << word
      end
      flags[path] = (entry.fetch("options", []) + entry.fetch("required", [])).map { |option| "--#{option}" }
      flags[path] += global_flags
      flags[path].delete("--server") if entry["local"]
    end
    # ASVS 1.2.5: Quote command metadata before writing it into shell code.
    contexts = (children.keys + flags.keys).uniq.map do |path|
      candidates = (children[path] + flags.fetch(path, global_flags)).uniq
      "#{path.shellescape}) candidates=#{candidates.join(" ").shellescape} ;;"
    end
    leaves = flags.keys.reject(&:empty?).map(&:shellescape).join("|")
    completion = libexec/"hlo-complete"
    completion.write <<~SH
      set -f
      context=
      pending=
      used=' '
      for word do
        if [ -n "$pending" ]; then
          pending=
          continue
        fi
        case "$word" in
          #{value_flags.map(&:shellescape).join("|")}) pending=1; used="$used$word " ;;
          -h) used="$used--help " ;;
          -*) used="$used$word " ;;
          *)
            case "$context" in
              #{leaves}) ;;
              *)
                [ -z "$context" ] && [ "$word" = help ] && continue
                context="${context:+$context }$word" ;;
            esac ;;
        esac
      done
      [ -n "$pending" ] && exit 0
      case "$context" in
        #{contexts.join("\n  ")}
        *) exit 0 ;;
      esac
      for candidate in $candidates; do
        case "$used" in
          *" $candidate "*) ;;
          *) printf '%s\\n' "$candidate" ;;
        esac
      done
    SH

    helper = completion.to_s.shellescape
    [bash_completion, zsh_completion, fish_completion].each(&:mkpath)
    (bash_completion/"hlo").write <<~SH
      _hlo() {
        local candidate current="${COMP_WORDS[COMP_CWORD]}"
        COMPREPLY=()
        while IFS= read -r candidate; do
          if [[ "$candidate" == "$current"* ]]; then
            COMPREPLY+=("$candidate")
          fi
        done < <(/bin/sh #{helper} "${COMP_WORDS[@]:1:COMP_CWORD-1}")
      }
      complete -F _hlo hlo
    SH
    (zsh_completion/"_hlo").write <<~SH
      #compdef hlo
      local -a candidates
      candidates=( ${(f)"$(/bin/sh #{helper} "${(@)words[2,CURRENT-1]}")"} )
      compadd -a candidates
    SH
    (fish_completion/"hlo.fish").write <<~SH
      function __hlo_complete
        set -l tokens (commandline -cpx)
        /bin/sh #{helper} $tokens[2..-1]
      end
      complete --command hlo --no-files --arguments '(__hlo_complete)'
    SH
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/hlo --version").strip
    help = JSON.parse(shell_output("#{bin}/hlo help --json --no-input"))
    commands = help.fetch("commands").map { |command| command.fetch("path") }
    assert_includes commands, "release"
    assert_includes commands, "flags condition"
    assert_includes commands, "users backpack add"
    assert_includes commands, "items list"
    item_edit = help.fetch("commands").find { |command| command.fetch("path") == "items edit" }
    refute_nil item_edit
    refute item_edit["local"], "items edit must target the game server"
    assert_includes item_edit.fetch("options"), "kind"
    assert_includes commands, "skill install"
    servers = JSON.parse(shell_output("#{bin}/hlo servers list --json")).fetch("servers")
    assert_equal "shared-dev", servers.first.fetch("name")

    assert_path_exists bash_completion/"hlo"
    assert_path_exists zsh_completion/"_hlo"
    assert_path_exists fish_completion/"hlo.fish"
    complete = "/bin/sh #{(libexec/"hlo-complete").to_s.shellescape}"
    assert_includes shell_output("#{complete} users backpack").lines.map(&:strip), "add"
    assert_includes shell_output("#{complete} --server shared-dev items list").lines.map(&:strip), "--rarity"
    assert_includes shell_output("#{complete} items edit flameshatter").lines.map(&:strip), "--kind"
    assert_empty shell_output("#{complete} items list --rarity")
  end
end
