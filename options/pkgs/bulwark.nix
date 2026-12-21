{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  google-fonts,
  nodejs,
  stdenv,
}:
buildNpmPackage (finalAttrs: {
  pname = "bulwark";
  version = "1.24.0";

  src = fetchFromGitHub {
    owner = "bulwarkmail";
    repo = "webmail";
    tag = finalAttrs.version;
    hash = "sha256-Nmleywd/sofK+6+pe0UguLO/wHpfZQbLvIsGDrRZ5lY=";
    leaveDotGit = true;
    postFetch = ''
      cd "$out"
      git rev-parse --short HEAD > $out/COMMIT
      find "$out" -name .git -print0 | xargs -0 rm -rf
    '';
  };
  npmDepsHash = "sha256-S0Z70lX9TYOFmE/Do/cvmsBVlqFikOj6Jm44GsSSnh4=";

  strictDeps = true;

  # Since 1.15 only Hanken Grotesk still comes from next/font/google.
  patches = [ ./01-localfont.patch ];

  configurePhase = ''
    runHook preConfigure

    mkdir -p app/fonts
    cp "${
      google-fonts.override { fonts = [ "HankenGrotesk" ]; }
    }/share/fonts/truetype/HankenGrotesk[wght].ttf" app/fonts/HankenGrotesk.ttf

    runHook postConfigure
  '';

  # Mirrors `npm run build`, but with webpack like the nixpkgs package.
  buildPhase = ''
    runHook preBuild

    export NEXT_TELEMETRY_DISABLED=1 GIT_COMMIT=$(cat COMMIT)
    node scripts/build-pst-worker.mjs
    node scripts/build-store-worker.mjs
    node scripts/build-plugin-sandbox.mjs
    node_modules/.bin/next build --webpack
    node scripts/standalone-guard.mjs

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir $out
    cp -R .next/standalone/. $out/
    cp -R public $out/public
    cp -R .next/static $out/.next/static

    makeWrapper ${nodejs}/bin/node $out/bin/bulwark \
      --add-flags "$out/server.js" \
      --set NODE_ENV production \
      --set NEXT_TELEMETRY_DISABLED 1

    runHook postInstall
  '';

  postInstall = ''
    # sharp picks its native binary by libc (detect-libc), so the copies built
    # for the other libc can never be loaded.
    rm -rf $out/node_modules/@img/*-${if stdenv.hostPlatform.isMusl then "linux" else "linuxmusl"}-*
  '';

  __structuredAttrs = true;

  meta = {
    description = "Modern, self-hosted webmail client for Stalwart Mail Server";
    homepage = "https://bulwarkmail.org";
    changelog = "https://github.com/bulwarkmail/webmail/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Only;
    mainProgram = "bulwark";
  };
})
