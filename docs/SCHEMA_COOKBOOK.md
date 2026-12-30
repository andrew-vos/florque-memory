# Domain schema cookbook

You can define any custom subject in Florque Memory with four plain building blocks: **types**, **fields**, **links**, and **rules**. If you prefer clicking controls over editing files, open `ui/studio.html` and switch to `4. What to track` to edit card types and rules visually.

## The four building blocks (`domain.yaml`)

Florque compiles friendly `types` / `fields` / `links` / `rules` YAML directly into its validator while keeping full compatibility with raw `*_linkml.yaml` schemas:

| Block | Purpose | Example |
|---|---|---|
| `types` | Categories of items in your domain | `Component`, `Claim`, `Character`, `Control` |
| `fields` | Values stored on an item (`string` default, or `integer`, `float`, `boolean`, `date`, `datetime`, or an `enums` name; add `list: true` for multiple values) | `severity: {type: Criticality, required: true}` |
| `links` | Directed connections to other types (`many: true` for multiple targets, `required: true` when mandatory) | `affects: {to: Component, many: true, required: true}` |
| `rules` | Conditional `when` and `require` completeness or proof checks | `when: {status: verified}` with `require: [evidence_url]` |

At load time, Florque checks that required links never form an uncreatable loop. If Type A requires a link to Type B and Type B requires a link back to Type A, `mem` reports the cycle immediately and tells you which link to make optional.

## Connecting tasks to your domain (`bridges.yaml`)

A bridge file lets standard project `WorkItem`, `Signal`, and `Deliverable` nodes point at your custom domain types so `mem context <id>` shows both planned tasks and affected domain records:

```yaml
name: workgraph-custom
bridges:
  - name: targets
    from: WorkItem
    to: [Component]
    description: This task modifies or depends on that component.
  - name: verifies
    from: Deliverable
    to: [Claim, Control]
    description: This deliverable provides concrete proof for that claim or control.
```

## Recipe 1: Software architecture and incident impact (`architecture.yaml`)

Track services, data stores, runtime calls, decisions, and risks so coding agents inspect downstream dependencies before editing a service:

```yaml
name: software_architecture
version: "1.0"
description: Services, data ownership, coupling interactions, decisions, and reliability findings.

enums:
  ComponentKind: [service, frontend, datastore, queue, gateway, external_api]
  Criticality: [low, medium, high, critical]
  FindingStatus: [proposed, open, accepted_risk, resolved]

types:
  System:
    description: Top-level product or bounded context.
    fields:
      id: {identifier: true}
      title: {required: true}
      summary: {required: true}
      slo_target: {description: "e.g. 99.95% checkout availability"}

  Component:
    description: A deployable service, queue, or datastore inside a System.
    fields:
      id: {identifier: true}
      title: {required: true}
      summary: {required: true}
      kind: {type: ComponentKind, required: true}
      technology: {description: "e.g. Blood v0.0.26, Postgres 17, Redis"}
      criticality: {type: Criticality, required: true}
    links:
      part_of: {to: System, required: true}
      owns_data: {to: DataEntity, many: true}

  DataEntity:
    description: A table, stream, or persistent dataset owned by one Component.
    fields:
      id: {identifier: true}
      title: {required: true}
      pii: {type: boolean}
      retention: {}

  Interaction:
    description: Runtime call or event stream from source Component to target Component.
    fields:
      id: {identifier: true}
      title: {required: true}
      protocol: {description: "gRPC, HTTP/JSON, Kafka, SQL"}
      failure_mode: {required: true, description: "What happens when target is slow or down?"}
    links:
      source: {to: Component, required: true}
      target: {to: Component, required: true}

  Finding:
    description: Discovered bottleneck, single point of failure, or security risk.
    fields:
      id: {identifier: true}
      title: {required: true}
      summary: {required: true}
      severity: {type: Criticality, required: true}
      status: {type: FindingStatus, required: true}
      resolution_uri: {description: "Postmortem or PR link proving fix"}
    links:
      affects: {to: Component, many: true, required: true}
    rules:
      - description: A resolved finding must link to resolution evidence.
        when: {status: resolved}
        require: [resolution_uri]
```

## Recipe 2: Marketing claims and proof (`marketing.yaml`)

Stop copywriting assistants from publishing unverified benchmarks, pricing promises, or legal assertions:

```yaml
name: marketing_claims
version: "1.0"
description: Customer segments, substantiated product claims, and published assets.

enums:
  ClaimState: [proposed, verified, expired, withdrawn]
  AssetKind: [landing_page, press_release, email_sequence, pitch_deck, ad_copy]

types:
  Audience:
    description: A customer segment and its buying objections.
    fields:
      id: {identifier: true}
      title: {required: true}
      pain_points: {list: true}

  EvidenceSource:
    description: Reproducible benchmark script, signed customer release, or legal approval.
    fields:
      id: {identifier: true}
      title: {required: true}
      uri: {required: true}
      verified_on: {type: date, required: true}

  Claim:
    description: Any factual product assertion that requires proof before publication.
    fields:
      id: {identifier: true}
      title: {required: true}
      exact_wording: {required: true}
      state: {type: ClaimState, required: true}
      disclaimers: {}
    links:
      backed_by: {to: EvidenceSource, many: true}
    rules:
      - description: A verified claim must cite at least one EvidenceSource.
        when: {state: verified}
        require: [backed_by]

  PublishedAsset:
    description: External copy relying on one or more Claims.
    fields:
      id: {identifier: true}
      title: {required: true}
      kind: {type: AssetKind, required: true}
      live_url: {}
    links:
      for_audience: {to: Audience, many: true}
      asserts_claim: {to: Claim, many: true, required: true}
```

## Recipe 3: Story and worldbuilding continuity (`worldbuilding.yaml`)

Keep multi-book characters, factions, locations, and timeline events consistent while holding brainstormed plot twists in `proposed`:

```yaml
name: story_worldbuilding
version: "1.0"
description: Canon characters, factions, locations, dated plot events, and continuity rules.

enums:
  CanonStatus: [proposed, canon, retconned]

types:
  StoryWorld:
    description: Root universe or series bible.
    fields:
      id: {identifier: true}
      title: {required: true}
      era: {}

  Faction:
    description: Guild, house, government, or crew.
    fields:
      id: {identifier: true}
      title: {required: true}
      summary: {required: true}
      status: {type: CanonStatus, required: true}
    links:
      part_of: {to: StoryWorld, required: true}

  Location:
    description: Planet, city, ship, or room (nestable).
    fields:
      id: {identifier: true}
      title: {required: true}
      sensory_notes: {}
      status: {type: CanonStatus, required: true}
    links:
      part_of: {to: [Location, StoryWorld], required: true}

  Character:
    description: Named character with motivations and current canon state.
    fields:
      id: {identifier: true}
      title: {required: true}
      motivation: {required: true}
      known_secrets: {list: true}
      status: {type: CanonStatus, required: true}
      debut_chapter_uri: {}
    links:
      part_of: {to: StoryWorld, required: true}
      allegiance: {to: Faction, many: true}
      last_seen_at: {to: Location}
    rules:
      - description: Canon characters must reference their debut chapter or scene note.
        when: {status: canon}
        require: [debut_chapter_uri]

  PlotEvent:
    description: An in-universe event anchoring timeline causality.
    fields:
      id: {identifier: true}
      title: {required: true}
      timeline_mark: {required: true, description: "e.g. Year 412, Day 19"}
      outcome: {required: true}
      status: {type: CanonStatus, required: true}
    links:
      part_of: {to: StoryWorld, required: true}
      takes_place_at: {to: Location, required: true}
      involves: {to: Character, many: true, required: true}
      caused_by: {to: PlotEvent, many: true}
```

## Recipe 4: Genealogy and primary archive citations (`genealogy.yaml`)

Keep unconfirmed namesake leads (`proposed`) separate from archive-proven family records (`confirmed`):

```yaml
name: genealogy_sources
version: "1.0"
description: GEDCOM-aligned people, unions, life events, historical places, and primary sources.

enums:
  ProofState: [proposed, confirmed, disputed]
  EventType: [birth, baptism, marriage, census, migration, death, burial]

types:
  FamilyTree:
    description: Root research tree.
    fields:
      id: {identifier: true}
      title: {required: true}
      scope_notes: {}

  ArchiveSource:
    description: Parish register, civil certificate, census roll, or passenger manifest.
    fields:
      id: {identifier: true}
      title: {required: true}
      repository_ref: {required: true, description: "Archive, fond, volume, folio/page"}
      scan_uri: {}
    links:
      part_of: {to: FamilyTree, required: true}

  Person:
    description: An individual recorded in historical documents.
    fields:
      id: {identifier: true}
      title: {required: true}
      name_variants: {list: true}
      state: {type: ProofState, required: true}
    links:
      part_of: {to: FamilyTree, required: true}
      cites: {to: ArchiveSource, many: true}
    rules:
      - description: Confirmed individuals must cite at least one ArchiveSource.
        when: {state: confirmed}
        require: [cites]

  LifeEvent:
    description: Dated life event linking people, places, and citations.
    fields:
      id: {identifier: true}
      title: {required: true}
      kind: {type: EventType, required: true}
      recorded_date: {required: true, description: "Exact date or phrase like ABT 1892"}
      state: {type: ProofState, required: true}
    links:
      part_of: {to: FamilyTree, required: true}
      principals: {to: Person, many: true, required: true}
      cites: {to: ArchiveSource, many: true}
    rules:
      - description: Confirmed events must cite an ArchiveSource.
        when: {state: confirmed}
        require: [cites]
```

## Recipe 5: Compliance and audit evidence (`compliance.yaml`)

Require collected audit evidence before any security or privacy control moves to `passing`:

```yaml
name: compliance_audit
version: "1.0"
description: Regulatory frameworks, controls, systems in scope, and signed evidence artifacts.

enums:
  ControlState: [proposed, implemented, passing, exception_granted]

types:
  Framework:
    description: Standard or regulation (e.g. SOC 2 Type II, ISO 27001, GDPR).
    fields:
      id: {identifier: true}
      title: {required: true}
      audit_period: {required: true}

  AuditEvidence:
    description: Immutable log export, policy sign-off, or pen-test report.
    fields:
      id: {identifier: true}
      title: {required: true}
      artifact_uri: {required: true}
      collected_on: {type: date, required: true}
    links:
      part_of: {to: Framework, required: true}

  Control:
    description: Specific safeguard required by the Framework.
    fields:
      id: {identifier: true}
      code: {required: true, description: "e.g. CC6.1"}
      title: {required: true}
      owner_handle: {required: true}
      state: {type: ControlState, required: true}
    links:
      part_of: {to: Framework, required: true}
      proven_by: {to: AuditEvidence, many: true}
    rules:
      - description: A passing control must link to collected AuditEvidence.
        when: {state: passing}
        require: [proven_by]
```
