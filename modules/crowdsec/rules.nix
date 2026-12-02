{ flake }:
let
  getConfig = hostname: flake.nixosConfigurations.${hostname}.config;
in
[
  rec {
    filename = "parsers/s02-enrich/forgejo-actions-whitelist.yaml";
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
    filename = "parsers/s02-enrich/whitelist-nix-cache.yaml";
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
    filename = "parsers/s02-enrich/whitelist-forgejo.yaml";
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
    filename = "appsec-configs/cusom/forgejo-rules.yaml";
    type = "appsec";
    name = "custom/forgejo-rules";
    content = ''
      name: ${name}

      inband:
        pre_eval:
          - filter: |
              req.URL.Path endsWith "/git-upload-pack"
            apply:
              - RemoveInBandRuleByID(901340)
              - RemoveInBandRuleByID(920420)
          - filter: |
              req.Method == "POST" &&
              req.URL.Path == "/api/actions/runner.v1.RunnerService/FetchTask"
            apply:
              - RemoveInBandRuleByID(901340)
              - RemoveInBandRuleByID(920420)
          - filter: |
              req.Host == "git.ole.blue" &&
              req.URL.Path endsWith ".gitignore"
            apply:
              - RemoveInBandRuleByID(930130)
    '';
  }
  (
    let
      rule = ruleType: ''
        pre_eval:
          - filter: |
              req.Method == "PUT" &&
              req.URL.Path startsWith "/_matrix/federation/v1/send/"
            apply:
              - Remove${ruleType}RuleByID(911100)
      '';
    in
    rec {
      filename = "appsec-configs/custom/matrix-exclusions.yaml";
      type = "appsec";
      name = "custom/matrix-exclusions";
      content = ''
        name: ${name}
        inband:
          ${rule "InBand"}

        outofband:
          ${rule "OutBand"}
      '';
    }
  )
  (
    let
      rule = ruleType: ''
        pre_eval:
          - filter: |
              req.URL.Path startsWith "/_matrix/client/"
            apply:
              - Remove${ruleType}RuleByID(901340)
              - Remove${ruleType}RuleByID(930120)
      '';
    in
    rec {
      filename = "appsec-configs/custom/matrix-client.yaml";
      type = "appsec";
      name = "custom/matrix-client";
      content = ''
        name: ${name}
        inband:
          ${rule "InBand"}

        outofband:
          ${rule "OutBand"}
      '';
    }
  )
  rec {
    filename = "appsec-configs/custom/mastodon-exclusion.yaml";
    type = "appsec";
    name = "custom/mastodon-exclusion";
    content = ''
      name: ${name}
      inband:
        pre_eval:
          - filter: |
              req.Host == "drogen.gratis"
            apply:
              - RemoveInBandRuleByID(920420)
    '';
  }

  # need to find a way to make this "conflict" with an existing rule that gets in simulation mode
  # rec {
  #   filename = "scenarios/crowdsecurity/crowdsec-appsec-outofband.yaml";
  #   type = "scenario";
  #   name = "custom/crowdsec-appsec-outofband";
  #   content = ''
  #     name: ${name}
  #     description: IP has made more than 30 requests that triggered out-of-band appsec rules
  #     type: leaky
  #     filter: evt.Parsed.source == 'crowdsec-appsec' && evt.Appsec.HasOutBandMatches == true && evt.Parsed.outofband_action in ["deny", "drop"]
  #     blackhole: 2m
  #     leakspeed: 30s
  #     capacity: 30
  #     labels:
  #       type: exploit
  #       behavior: "http:exploit"
  #       remediation: true
  #       confidence: 1
  #       spoofable: 0
  #       classification:
  #         - attack.T1190
  #       label: "Triggered multiple OutOfBand CrowdSec AppSec rules"
  #       service: http
  #     groupby: "evt.Meta.source_ip"
  #   '';
  # }
]
