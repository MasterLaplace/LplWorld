-- /////////////////////////////////////////////////////////////////////////////
--  @file xmake.lua
--  @brief LplWorld: the game as a cartridge, baked by LplPlugin's tool.
--
--  The game is data, not code. Every game/*.lplscene is baked into a .lplpak
--  that every runtime reads as it is: the host server and client, LplKernel's
--  client and server profiles, and the site that boots the kernel in v86. So
--  the game has no build matrix of its own; only the engine builds per target.
--
--  The engine enters as one tool, lpl-bake, which the package below builds from
--  LplPlugin at a pinned commit. That commit is this repository's lock on the
--  engine, the way DEPENDENCIES.lock is LplKernel's. It is not a submodule: the
--  game needs one tool of the engine, not its sources.
-- /////////////////////////////////////////////////////////////////////////////

set_project("lplworld")
set_xmakever("3.1.1")
includes("@builtin/xpack")

-- lpl-bake from LplPlugin, built from source at the pinned commit. Moving the
-- engine forward is changing this one line, and the cartridge it bakes with it.
package("lplplugin-bake")
    set_kind("binary")
    set_homepage("https://github.com/MasterLaplace/LplPlugin")
    set_description("LplPlugin's tool that bakes a .lplscene into a .lplpak.")
    add_urls("https://github.com/MasterLaplace/LplPlugin.git")
    add_versions("0.14.0", "61fcd8ff384e032529e47142e18d71d6c3050a91")
    on_install(function (package)
        os.vrunv("xmake", {"f", "-y", "-m", "release", "--renderer=n"})
        os.vrunv("xmake", {"build", "-y", "lpl-bake"})
        os.cp(path.join("build", "$(plat)", "$(arch)", "release", "lpl-bake"), package:installdir("bin"))
    end)
    on_test(function (package)
        -- lpl-bake with no argument prints its usage and exits with an error,
        -- so the test only checks that the binary is in place.
        assert(os.isfile(path.join(package:installdir("bin"), "lpl-bake")))
    end)
package_end()

add_requires("lplplugin-bake 0.14.0")

-- Every game/*.lplscene becomes build/<name>.lplpak, with its Reed-Solomon parity.
target("cartridge")
    set_kind("phony")
    add_packages("lplplugin-bake")
    on_build(function (target)
        local bake = path.join(target:pkg("lplplugin-bake"):installdir(), "bin", "lpl-bake")
        os.mkdir("build")
        for _, scene in ipairs(os.files("game/*.lplscene")) do
            os.vrunv(bake, {"--ecc", scene, path.join("build", path.basename(scene) .. ".lplpak")})
        end
    end)
target_end()

-- The release archives: build/xpack/lplworld/lplworld.zip and lplworld.tar.gz.
xpack("lplworld")
    set_formats("zip", "targz")
    set_title("LplWorld cartridge")
    set_description("The game cartridge, baked from game/*.lplscene by LplPlugin's lpl-bake.")
    add_targets("cartridge")
    add_installfiles("build/*.lplpak", {prefixdir = "cartridges"})
xpack_end()
