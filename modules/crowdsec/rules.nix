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
    filename = "appsec-configs/custom/matrix-exclusions.yaml";
    type = "appsec";
    name = "custom/matrix-exclusions";
    content = ''
      name: ${name}
      inband:
        pre_eval:
          - filter: |
              req.Method == "PUT" &&
              req.URL.Path startsWith "/_matrix/federation/v1/send/"
            apply:
              - RemoveInBandRuleByID(911100)
    '';
  }
]
