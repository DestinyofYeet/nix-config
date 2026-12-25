{ flake }:
let
  getConfig = hostname: flake.nixosConfigurations.${hostname}.config;

  removeRuleId = id: "RemoveInBandRuleByID(${toString id})";
  removeRules = rules: map (x: removeRuleId x) rules;

  mkAppsec = filters: {
    inband = {
      pre_eval = filters;
    };
  };

  request = {
    method = "req.Method";
    url = {
      path = "req.URL.Path";
    };
    host = "req.Host";
  };
in
[
  {
    # could be set to false
    enable = true;
    type = "parser";
    name = "local/forgejo-worker-whitelist";
    description = "Allow Forgejo Actions FetchTask requests";
    content = {
      whitelist = {
        reason = "Forgejo actions runner FetchTask polling";
        expression = [
          "evt.Meta.http_verb == 'POST' && evt.Meta.http_path == '/api/actions/runner.v1.RunnerService/FetchTask' && evt.Parsed.http_user_agent startsWith 'forgejo-runner/'"
        ];
      };
    };
  }
  {
    type = "parser";
    name = "local/whitelist-forgejo";
    description = "Allow git clones from forgejo";
    content = {
      whitelist = {
        reason = "Forgejo git-clone";
        expression = [
          "evt.Meta.http_path endsWith '/git-upload-pack' && evt.Meta.http_user_agent startsWith 'git'"
        ];
      };
    };
  }
  {
    type = "parser";
    name = "local/whitelist-nix-cache";
    description = "Allow nix-cache to be queried";
    content = {
      whitelist = {
        reason = "Nix-cache traffic";
        expression = [
          "(evt.Meta.http_path endsWith '.narinfo' || evt.Meta.http_path startsWith '/nar')"
        ];
      };
    };
  }
  {
    type = "parser";
    name = "local/whitelist-matrix";
    description = "Allow matrix traffic";
    content = {
      whitelist = {
        reason = "Matrix traffic";
        expression = [
          "evt.Meta.http_path startsWith '/_matrix/client'"
        ];
      };
    };
  }
  {
    type = "parser";
    name = "local/mail-rules";
    description = "Allow mail traffic";
    content = {
      whitelist = {
        reason = "Mail traffic";
        expression = [
          "evt.Meta.http_path startsWith '/jmap' && evt.Meta.http_verb == 'POST'"
        ];
      };
    };
  }
  {
    type = "parser";
    name = "local/netbird-rules";
    description = "Allow netbird traffic";
    content = {
      whitelist = {
        reason = "Netbird traffic";
        expression = [
          "evt.Meta.http_path startsWith '/management' || evt.Meta.http_path startsWith '/signalexchange.SignalExchange'"
        ];
      };
    };
  }
  {
    type = "appsec";
    name = "custom/forgejo-rules";
    content = {
      inband = {
        pre_eval = [
          {
            filter = "${request.url.path} endsWith '/git-upload-pack'";
            apply = [
              (removeRuleId 901340)
              (removeRuleId 920420)
            ];
          }
          {
            filter = "${request.method} == 'POST' && ${request.url.path} startsWith '/api/actions/runner.v1.RunnerService'";
            apply = [
              (removeRuleId 901340)
              (removeRuleId 920420)
            ];
          }
          {
            filter = "${request.host} == '${(getConfig "teapot").services.forgejo.settings.DEFAULT.APP_NAME}' && ${request.url.path} endsWith '.gitignore'";
            apply = [
              (removeRuleId 930130)
            ];
          }
        ];
      };
    };
  }

  {
    type = "appsec";
    name = "custom/matrix-rules";
    content = {
      inband = {
        pre_eval = [
          {
            filter = ''
              ${request.method} == "PUT" &&
              ${request.url.path} startsWith "/_matrix/federation/v1/send/"
            '';
            apply = [
              (removeRuleId 911100)
            ];
          }
          {
            filter = "${request.url.path} startsWith '/_matrix/client/'";
            apply = [
              (removeRuleId 901340)
              (removeRuleId 930120)
              (removeRuleId 911100)
              (removeRuleId 942290)
            ];
          }
        ];
      };
    };
  }
  {
    type = "appsec";
    name = "custom/mastodon-rules";
    content = {
      inband = {
        pre_eval = [
          {
            filter = "${request.host} == '${(getConfig "teapot").services.mastodon.localDomain}'";
            apply = [
              (removeRuleId 920420)
            ];
          }
        ];
      };
    };
  }
  {
    type = "appsec";
    name = "custom/stalwart";
    content = {
      inband = {
        pre_eval = [
          {
            filter = ''
              ${request.method} == "POST" &&
              ${request.host} == "mail.ole.blue"
            '';
            apply = [
              (removeRuleId 932115)
              (removeRuleId 932120)
              (removeRuleId 941100)
              (removeRuleId 941160)
              (removeRuleId 930120)
              (removeRuleId 941160)
              (removeRuleId 920420)
              (removeRuleId 921130)
              (removeRuleId 941130)
              (removeRuleId 941180)
            ];
          }
          {
            filter = ''
              ${request.host} == "webmail.ole.blue" &&
              ${request.url.path} startsWith "/api"
            '';
            apply = [
              (removeRuleId 911100)
              (removeRuleId 901340)
              (removeRuleId 932260)
            ];
          }
        ];
      };
    };
  }
  {
    type = "appsec";
    name = "custom/mealie-rules";
    content = {
      inband = {
        pre_eval = [
          {
            filter = "${request.host} == 'recipes.ole.blue'";
            apply = [
              (removeRuleId 911100)
            ];
          }
        ];
      };
    };
  }
  {
    type = "appsec";
    name = "custom/strichliste-demo";
    content = mkAppsec [
      {
        filter = "${request.host} == 'demo.strichliste.rs'";
        apply = removeRules [
          920180
          920420
        ];
      }
    ];
  }
  {
    type = "appsec";
    name = "custom/vaultwarden";
    content = mkAppsec [
      {
        filter = "${request.host} == 'vault.ole.blue'";
        apply = removeRules [
          911100
          932125
        ];
      }
    ];
  }
  {
    type = "appsec";
    name = "custom/netbird";
    content = mkAppsec [
      {
        filter = ''
          ${request.host} == "netbird.ole.blue" &&
          (
            ${request.url.path} startsWith "/management" ||
            ${request.url.path} startsWith "/signalexchange"
          )
        '';
        apply = removeRules [ 901340 ];
      }
    ];
  }
]
