{ config, lib, pkgs, mattpocock-skills, vercel-agent-skills, components-build, ui-sdk, anthropic-skills, hallmark, gridlines, make-interfaces-feel-better, impeccable, ... }:

let
  repo = "${config.home.homeDirectory}/development/dotfiles";

  # Names of the skill directories directly under `dir`.
  skillNames = dir:
    builtins.attrNames (lib.filterAttrs
      (name: type: type == "directory" && builtins.pathExists (dir + "/${name}/SKILL.md"))
      (builtins.readDir dir));

  # Every bucket except deprecated/. Links point into the store, so these
  # update on `nix flake update`, not on `git pull`.
  mattpocock = lib.concatMapAttrs
    (bucket: type:
      lib.optionalAttrs (type == "directory" && bucket != "deprecated") (lib.genAttrs
        (skillNames "${mattpocock-skills}/skills/${bucket}")
        (name: "${mattpocock-skills}/skills/${bucket}/${name}")))
    (builtins.readDir "${mattpocock-skills}/skills");

  # Skills picked from vercel repos, each named after its SKILL.md.
  vercel = {
    vercel-react-best-practices = "${vercel-agent-skills}/skills/react-best-practices";
    vercel-composition-patterns = "${vercel-agent-skills}/skills/composition-patterns";
    vercel-react-native-skills = "${vercel-agent-skills}/skills/react-native-skills";
    building-components = "${components-build}/skills/building-components";
    ui-sdk = "${ui-sdk}/packages/core/skills/ui-sdk";
  };

  external = {
    frontend-design = "${anthropic-skills}/skills/frontend-design";
    hallmark = "${hallmark}/skills/hallmark";
    gridlines = "${gridlines}/skills/gridlines";
    make-interfaces-feel-better = "${make-interfaces-feel-better}/skills/make-interfaces-feel-better";
  };

  # Listed from the flake source, so a new skill needs `git add` and a switch.
  # Links point at the checkout, so edits to an existing skill are live.
  own = lib.genAttrs (skillNames ../.agents/skills)
    (name: config.lib.file.mkOutOfStoreSymlink "${repo}/.agents/skills/${name}");

  # Ours win name collisions (handoff, retro, teach).
  skills = mattpocock // {
    code-review = pkgs.applyPatches {
      name = "code-review";
      src = mattpocock.code-review;
      patches = [ ./code-review.patch ];
    };
  } // vercel // external // own;
in
{
  # One link per skill, never the whole directory: other installers
  # (`npx skills`, plugins) also write into ~/.claude/skills and ~/.agents/skills.
  home.file = lib.concatMapAttrs
    (name: source: {
      ".claude/skills/${name}".source = source;
      ".agents/skills/${name}".source = source;
    })
    skills // {
    # Upstream builds one variant per harness, so each directory gets its own.
    ".claude/skills/impeccable".source = "${impeccable}/.claude/skills/impeccable";
    ".agents/skills/impeccable".source = "${impeccable}/.agents/skills/impeccable";
  };

  # Migration from the old link scripts. Their symlinks sit where home-manager
  # now puts its own, and `-b hm-bak` would keep them as duplicate
  # `<name>.hm-bak` skills. Matches any dotfiles checkout, because some
  # machines ran the scripts from another path. Remove once every machine has
  # switched.
  home.activation.removeScriptSkillLinks = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
    for dest in "$HOME/.claude/skills" "$HOME/.agents/skills"; do
      for link in "$dest"/*; do
        [ -L "$link" ] || continue
        case "$(readlink "$link")" in
          */dotfiles/.agents/skills/* | */dotfiles/proposales/skills/* | \
          "${config.home.homeDirectory}/development/mattpocock-skills/"*)
            run rm "$link"
            ;;
        esac
      done
    done
  '';
}
