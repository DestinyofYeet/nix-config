{ flake }:
let
  getConfig = hostname: flake.nixosConfigurations.${hostname}.config;

  removeRuleId = id: "RemoveInBandRuleByID(${toString id})";

  request = {
    method = "req.Method";
    url = {
      path = "req.URL.Path";
    };
    host = "req.Host";
  };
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
    filename = "s02-enrich/mail-rules.yaml";
    type = "parser";
    name = "local/mail-rules";
    content = ''
      name: ${name}
      description: "Allow mail traffic"

      whitelist:
        reason: "Mail traffix"
        expression:
        - evt.Meta.http_path startsWith "/jmap" && evt.Meta.http_verb == "POST"
    '';
  }
  rec {
    filename = "s02-enrich/netbird.yaml";
    type = "parser";
    name = "local/netbird-rules";
    content = ''
      name: ${name}
      description: "Allow netbird traffic"

      whitelist:
        reason: "Netbird traffic"
        expression:
        - evt.Meta.http_path startsWith "/management" || evt.Meta.http_path startsWith "/signalexchange.SignalExchange"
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
              ${request.url.path} endsWith "/git-upload-pack"
            apply:
              - ${removeRuleId 901340}
              - ${removeRuleId 920420}
          - filter: |
              ${request.method} == "POST" &&
              ${request.url.path} startsWith "/api/actions/runner.v1.RunnerService"
            apply:
              - ${removeRuleId 901340}
              - ${removeRuleId 920420}
          - filter: |
              ${request.host} == "${(getConfig "teapot").services.forgejo.settings.DEFAULT.APP_NAME}" &&
              ${request.url.path} endsWith ".gitignore"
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
              ${request.method} == "PUT" &&
              ${request.url.path} startsWith "/_matrix/federation/v1/send/"
            apply:
              - ${removeRuleId 911100}
          - filter: |
              ${request.url.path} startsWith "/_matrix/client/"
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
              ${request.host} == "${(getConfig "teapot").services.mastodon.localDomain}"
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
              ${request.method} == "POST" &&
              ${request.host} == "mail.ole.blue"
            apply:
              - ${removeRuleId 932115}
              - ${removeRuleId 932120}
              - ${removeRuleId 941100}
              - ${removeRuleId 941160}
              - ${removeRuleId 930120}
              - ${removeRuleId 941160}
              - ${removeRuleId 920420}

          - filter: |
              ${request.host} == "webmail.ole.blue" &&
              ${request.url.path} startsWith "/api"
            apply:
              - ${removeRuleId 911100}
              - ${removeRuleId 901340}
              - ${removeRuleId 932260}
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
              ${request.host} == "recipes.ole.blue"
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
              ${request.host} == "demo.strichliste.rs"
            apply:
              - ${removeRuleId 920180}
              - ${removeRuleId 920420}
    '';
  }
  rec {
    filename = "${name}.yaml";
    type = "appsec";
    name = "custom/vaultwarden";
    content = ''
      name: ${name}

      inband:
        pre_eval:
          - filter: |
              ${request.host} == "vault.ole.blue"
            apply:
              - ${removeRuleId 911100}
              - ${removeRuleId 932125}
    '';
  }
  rec {
    filename = "${name}.yaml";
    type = "appsec";
    name = "custom/netbird";
    content = ''
      name: ${name}

      inband:
        pre_eval:
          - filter: |
              ${request.host} == "netbird.ole.blue" &&
              (
                ${request.url.path} startsWith "/management" ||
                ${request.url.path} startsWith "/signalexchange"
              )
            apply:
            - ${removeRuleId 901340}

    '';
  }
]
