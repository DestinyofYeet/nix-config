{ flake }:
let
  getConfig = hostname: flake.nixosConfigurations.${hostname}.config;

  removeRuleId = id: "RemoveInBandRuleByID(${toString id})";
in
[
  rec {
    filename = "s02-enrich/forgejo-actions-whitelist.yaml";
    # could be set to false
    enable = true;
    type = "parser";
    name = "local/forgejo-worker-whitelist";
    content = ''
      name: ${name}
      description: "Allow Forgejo Actions FetchTask requests"

      filter: "evt.Meta.service == 'http' && evt.Meta.log_type == 'http_access-log'"

      whitelist:
        reason: "Forgejo Actions runner FetchTask polling"
        expression:
          - "evt.Meta.http_verb == 'POST' && evt.Meta.http_path == '/api/actions/runner.v1.RunnerService/FetchTask' && evt.Parsed.http_user_agent startsWith 'forgejo-runner/'"
    '';
  }
  rec {
    filename = "s02-enrich/whitelist-forgejo.yaml";
    type = "parser";
    name = "local/whitelist-forgejo";
    content = ''
      name: ${name}
      description: "Allow git clones from forgejo"

      whitelist:
        reason: "Forgejo git-clone"
        expression:
        - evt.Meta.http_path endsWith "/git-upload-pack" && evt.Meta.http_user_agent startsWith "git"
    '';
  }
  rec {
    filename = "s02-enrich/whitelist-nix-cache.yaml";
    type = "parser";
    name = "local/whitelist-nix-cache";
    content = ''
      name: ${name}
      description: "Allow nix-cache to be queried"

      whitelist:
        reason: "Nix-cache traffic"
        expression:
          - "(evt.Meta.http_path endsWith '.narinfo' || evt.Meta.http_path startsWith '/nar')"
    '';
  }
  rec {
    filename = "s02-enrich/matrix-rules.yaml";
    type = "parser";
    name = "local/whitelist-matrix";
    content = ''
      name: ${name}
      description: "Allow matrix traffic"

      whitelist:
        reason: "Matrix traffic"
        expression:
          - evt.Meta.http_path startsWith "/_matrix/client"
    '';
  }
  rec {
    filename = "${name}.yaml";
    type = "appsec";
    name = "custom/forgejo-rules";
    content = ''
      name: ${name}

      inband:
        pre_eval:
          - filter: |
              req.URL.Path endsWith "/git-upload-pack"
            apply:
              - ${removeRuleId 901340}
              - ${removeRuleId 920420}
          - filter: |
              req.Method == "POST" &&
              req.URL.Path startsWith "/api/actions/runner.v1.RunnerService"
            apply:
              - ${removeRuleId 901340}
              - ${removeRuleId 920420}
          - filter: |
              req.Host == "${(getConfig "teapot").services.forgejo.settings.DEFAULT.APP_NAME}" &&
              req.URL.Path endsWith ".gitignore"
            apply:
              - ${removeRuleId 930130}
    '';
  }
  rec {
    filename = "${name}.yaml";
    type = "appsec";
    name = "custom/matrix-rules";
    content = ''
      name: ${name}

      inband:
        pre_eval:
          - filter: |
              req.Method == "PUT" &&
              req.URL.Path startsWith "/_matrix/federation/v1/send/"
            apply:
              - ${removeRuleId 911100}
          - filter: |
              req.URL.Path startsWith "/_matrix/client/"
            apply:
              - ${removeRuleId 901340}
              - ${removeRuleId 930120}
              - ${removeRuleId 911100}
              - ${removeRuleId 942290}
    '';
  }
  rec {
    filename = "${name}.yaml";
    type = "appsec";
    name = "custom/mastodon-rules";
    content = ''
      name: ${name}
      inband:
        pre_eval:
          - filter: |
              req.Host == "${(getConfig "teapot").services.mastodon.localDomain}"
            apply:
              - ${removeRuleId 920420}
    '';
  }
  rec {
    filename = "${name}.yaml";
    type = "appsec";
    name = "custom/stalwart";
    content = ''
      name: ${name}

      inband:
        pre_eval:
          - filter: |
              req.Method == "POST" &&
              req.Host == "mail.ole.blue"
            apply:
              - ${removeRuleId 932115}

          - filter: |
              req.Host == "webmail.ole.blue" &&
              req.URL.Path startsWith "/jmap"
            apply:
              - ${removeRuleId 921120}
    '';
  }
  rec {
    filename = "${name}.yaml";
    type = "appsec";
    name = "custom/mealie-rules";
    content = ''
      name: ${name}

      inband:
        pre_eval:
          - filter: |
              req.Host == "recipes.ole.blue"
            apply:
              - ${removeRuleId 911100}
    '';
  }
  rec {
    filename = "${name}.yaml";
    type = "appsec";
    name = "custom/strichliste-demo";
    content = ''
      name: ${name}

      inband:
        pre_eval:
          - filter: |
              req.Host == "demo.strichliste.rs"
            apply:
              - ${removeRuleId 920180}
              - ${removeRuleId 920420}
    '';
  }
]
