#!/usr/bin/env python3
"""Static validation suite for the World Siren & Tornado Roblox project."""

import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "src"
RBXLX_PATH = ROOT / "WorldSirenTornado.rbxlx"
PROJECT_JSON_PATH = ROOT / "default.project.json"

EXPECTED_SCRIPTS = {
    ("ModuleScript", "SirenConfig"): "ReplicatedStorage/SirenConfig.luau",
    ("Script", "WorldBuilder"): "ServerScriptService/WorldBuilder.server.luau",
    ("Script", "SirenManager"): "ServerScriptService/SirenManager.server.luau",
    ("Script", "TornadoManager"): "ServerScriptService/TornadoManager.server.luau",
    (
        "LocalScript",
        "SirenAudioClient",
    ): "StarterPlayer/StarterPlayerScripts/SirenAudioClient.client.luau",
    (
        "LocalScript",
        "GameController",
    ): "StarterPlayer/StarterPlayerScripts/GameController.client.luau",
}

EXPECTED_COUNTRIES = ["USA", "UK", "JPN", "DEU", "FRA", "ISR"]


def strip_luau_comments_and_strings(code: str) -> str:
    """Replace comments and string literals with whitespace while preserving tokens."""
    out: list[str] = []
    i = 0
    n = len(code)

    while i < n:
        ch = code[i]
        # Long comment --[[ ... ]]
        if code.startswith("--[[", i):
            end = code.find("]]", i + 4)
            if end == -1:
                break
            out.append(" ")
            i = end + 2
            continue
        # Single-line comment -- ...
        if code.startswith("--", i):
            end = code.find("\n", i)
            if end == -1:
                break
            out.append("\n")
            i = end + 1
            continue
        # Long string [[ ... ]]
        if code.startswith("[[", i):
            end = code.find("]]", i + 2)
            if end == -1:
                break
            out.append(" STR ")
            i = end + 2
            continue
        # Quoted string "..." or '...'
        if ch in ('"', "'"):
            quote = ch
            i += 1
            while i < n:
                if code[i] == "\\":
                    i += 2
                    continue
                if code[i] == quote:
                    i += 1
                    break
                i += 1
            out.append(" STR ")
            continue
        out.append(ch)
        i += 1

    return "".join(out)


def check_luau_block_balance(path: Path, raw: str) -> list[str]:
    """Check Luau block openers vs end/until, allowing Luau if-then-else expressions."""
    errors: list[str] = []
    cleaned = strip_luau_comments_and_strings(raw)
    tokens = re.findall(
        r"[A-Za-z_][A-Za-z0-9_]*|[0-9]+(?:\.[0-9]+)?|\.\.|==|~=|<=|>=|[=(),{}\[\]+\-*/<>~:#]",
        cleaned,
    )

    expr_prefix_tokens = {
        "=",
        "(",
        ",",
        "{",
        "[",
        "return",
        "and",
        "or",
        "not",
        "+",
        "-",
        "*",
        "/",
        "<",
        ">",
        "<=",
        ">=",
        "==",
        "~=",
        "..",
    }

    stack: list[str] = []
    i = 0
    while i < len(tokens):
        tok = tokens[i]
        prev = tokens[i - 1] if i > 0 else ""

        if tok == "function":
            # Check for type signatures like `->`? Function types in Luau are rare unless `export type`.
            stack.append("function")
        elif tok == "if":
            if prev in expr_prefix_tokens:
                # Luau inline if-then-else expression has no `end`
                stack.append("if_expr")
            else:
                stack.append("if")
        elif tok == "else":
            if stack and stack[-1] == "if_expr":
                stack.pop()
        elif tok == "for":
            stack.append("for")
        elif tok == "while":
            stack.append("while")
        elif tok == "repeat":
            stack.append("repeat")
        elif tok == "end":
            # Pop any unclosed if_expr shouldn't remain, only block openers
            if not stack:
                errors.append(f"{path.name}: unexpected 'end' with empty block stack")
            else:
                top = stack.pop()
                if top == "repeat":
                    errors.append(f"{path.name}: 'repeat' closed by 'end' instead of 'until'")
                elif top == "if_expr":
                    errors.append(f"{path.name}: 'if_expr' reached 'end'")
        elif tok == "until":
            if not stack or stack[-1] != "repeat":
                errors.append(f"{path.name}: unexpected 'until' without matching 'repeat'")
            else:
                stack.pop()
        i += 1

    if stack:
        errors.append(f"{path.name}: unclosed blocks remaining: {stack}")
    return errors


def main() -> int:
    failures: list[str] = []

    # 1. Check default.project.json
    if not PROJECT_JSON_PATH.exists():
        failures.append("Missing default.project.json")
    else:
        try:
            proj = json.loads(PROJECT_JSON_PATH.read_text(encoding="utf-8"))
            if "tree" not in proj:
                failures.append("default.project.json missing 'tree' key")
        except json.JSONDecodeError as exc:
            failures.append(f"Invalid default.project.json: {exc}")

    # 2. Check all Luau files exist, block-balanced, no deprecated calls
    luau_texts: dict[str, str] = {}
    for _, rel_path in EXPECTED_SCRIPTS.items():
        fpath = SRC_DIR / rel_path
        if not fpath.exists():
            failures.append(f"Missing Luau file: {fpath}")
            continue
        raw = fpath.read_text(encoding="utf-8")
        luau_texts[rel_path] = raw
        failures.extend(check_luau_block_balance(fpath, raw))

        cleaned = strip_luau_comments_and_strings(raw)
        if re.search(r"(?<![A-Za-z0-9_.])wait\s*\(", cleaned):
            failures.append(f"{fpath.name}: uses deprecated wait() instead of task.wait()")
        if "BodyVelocity" in cleaned:
            failures.append(f"{fpath.name}: uses deprecated BodyVelocity")

    # 3. Check SirenConfig country IDs, 27 real siren models, 13 spots & RemoteEvent consistency
    config_src = luau_texts.get("ReplicatedStorage/SirenConfig.luau", "")
    world_builder_src = luau_texts.get("ServerScriptService/WorldBuilder.server.luau", "")
    for cid in EXPECTED_COUNTRIES:
        if f'"{cid}"' not in config_src:
            failures.append(f"SirenConfig missing country ID '{cid}'")

    spots_blocks = re.findall(r"\bspots\s*=\s*\{", config_src)
    if len(spots_blocks) < len(EXPECTED_COUNTRIES):
        failures.append(f"Expected {len(EXPECTED_COUNTRIES)} country 'spots' blocks, found {len(spots_blocks)}")

    spot_entries = re.findall(r"\bpadRadius\s*=", config_src)
    if len(spot_entries) < 13:
        failures.append(f"Expected at least 13 regional spots, found {len(spot_entries)}")

    expected_models = [
        "Federal Signal Thunderbolt 1000T",
        "Federal Signal 2001-130",
        "Chrysler Air Raid Siren (V8)",
        "Whelen WPS-2908 Omni",
        "Federal Signal EOWS*612 (SiraTone)",
        "ACA Penetrator-50 (P-50)",
        "H.O.R. Siro-Drone",
        "Carter Brothers 4HP Double-Ended",
        "Gents of Leicester Tritone",
        "Secomak CS8 Civil Defense",
        "Klaxon GP12 Dual-Horn",
        "TOA TC-651M Bousai Musen",
        "TOA Vertical Horn Array",
        "Yamaha MS-10 Motor Siren",
        "UNI-PEX H-542 Coastal Array",
        "Elektror / Hörmann E57",
        "Hörmann HLS 273",
        "Siemens Fm Si 40 Doppeldach",
        "Sonnenburg SES 2400 (MoWaS)",
        "KM Europ 8-Port (RNA)",
        "Hörmann ECN 2400 (SAIP)",
        "KM Europ 10-Port (S10)",
        "Kockum Sonics Tyfon (EDF Dam)",
        "Hörmann ECN 3000 (Pikud HaOref)",
        "ATI Systems HPSS32 (Tzeva Adom)",
        "Federal Signal Modulator 6024",
        "Historic Haga S4A Rotor",
    ]
    for model_name in expected_models:
        if model_name not in config_src:
            failures.append(f"SirenConfig missing real siren model '{model_name}'")

    expected_visual_types = [
        "thunderbolt_1000t",
        "fedsig_2001_130",
        "chrysler_air_raid",
        "whelen_wps2908",
        "eows_612",
        "aca_p50",
        "hor_siro_drone",
        "carter_4hp",
        "gents_tritone",
        "secomak_cs8",
        "klaxon_gp12",
        "toa_tc651m",
        "toa_line_array",
        "yamaha_ms10",
        "unipex_coastal",
        "elektror_e57",
        "hormann_hls273",
        "siemens_fmsi40",
        "sonnenburg_ses2400",
        "km_europ_8port",
        "hormann_ecn2400",
        "motralec_km10",
        "kockum_tyfon",
        "hormann_ecn3000",
        "ati_hpss32",
        "fedsig_modulator",
        "haga_s4a_rotor",
    ]
    for vt in expected_visual_types:
        if f'"{vt}"' not in config_src:
            failures.append(f"SirenConfig missing visualType '{vt}'")
        if f'"{vt}"' not in world_builder_src:
            failures.append(f"WorldBuilder missing geometry branch for visualType '{vt}'")

    expected_landmarks = [
        "usa_gateway_arch",
        "usa_willis_tower",
        "usa_capitol",
        "usa_space_needle",
        "usa_golden_gate",
        "usa_empire_state",
        "usa_statue_liberty",
        "uk_big_ben",
        "uk_tower_bridge",
        "uk_gherkin",
        "uk_stonehenge",
        "uk_windsor_castle",
        "jpn_tokyo_tower",
        "jpn_torii_gate",
        "jpn_pagoda",
        "jpn_himeji_castle",
        "jpn_skytree",
        "fra_eiffel_tower",
        "fra_arc_de_triomphe",
        "fra_louvre_pyramid",
        "fra_notre_dame",
        "fra_pont_du_gard",
        "deu_brandenburg_gate",
        "deu_neuschwanstein",
        "deu_fernsehturm",
        "deu_cologne_cathedral",
        "deu_reichstag",
        "isr_dome_of_rock",
        "isr_azrieli_towers",
        "isr_tower_of_david",
        "isr_masada_fortress",
        "isr_shrine_of_book",
    ]
    for lm in expected_landmarks:
        if f'"{lm}"' not in world_builder_src:
            failures.append(f"WorldBuilder missing landmark builder branch '{lm}'")

    tornado_mgr_src = luau_texts.get("ServerScriptService/TornadoManager.server.luau", "")
    if 'IsA("Model")' not in tornado_mgr_src:
        failures.append('TornadoManager missing IsA("Model") destructible landmark handler')

    defined_remotes = set(
        re.findall(r"^\s*([A-Za-z0-9_]+)\s*=\s*\"([A-Za-z0-9_]+)\"", config_src, re.M)
    )
    remote_keys = {k for k, _ in defined_remotes}
    for rel_path, raw in luau_texts.items():
        for ref_key in re.findall(r"SirenConfig\.REMOTES\.([A-Za-z0-9_]+)", raw):
            if ref_key not in remote_keys:
                failures.append(f"{rel_path}: references unknown REMOTES.{ref_key}")

    # 4. Validate WorldSirenTornado.rbxlx XML and script contents
    if not RBXLX_PATH.exists():
        failures.append(f"Missing {RBXLX_PATH}")
    else:
        try:
            tree = ET.parse(RBXLX_PATH)
            root = tree.getroot()
            if root.tag != "roblox":
                failures.append(f".rbxlx root tag is '{root.tag}', expected 'roblox'")

            # Check Baseplate & SpawnLocation use lowercase size tag
            for part_cls in ("Part", "SpawnLocation"):
                for item in root.findall(f".//Item[@class='{part_cls}']"):
                    props = item.find("Properties")
                    if props is not None:
                        if props.find("Vector3[@name='Size']") is not None:
                            failures.append(f".rbxlx {part_cls} uses uppercase Vector3 name='Size' instead of 'size'")
                        if props.find("Vector3[@name='size']") is None:
                            failures.append(f".rbxlx {part_cls} missing Vector3 name='size'")

            found_scripts: dict[tuple[str, str], str] = {}
            for cls_name in ("ModuleScript", "Script", "LocalScript"):
                for item in root.findall(f".//Item[@class='{cls_name}']"):
                    props = item.find("Properties")
                    if props is None:
                        continue
                    name_el = props.find("string[@name='Name']")
                    src_el = props.find("ProtectedString[@name='Source']")
                    if name_el is not None and src_el is not None and name_el.text:
                        found_scripts[(cls_name, name_el.text)] = src_el.text or ""

            for key, rel_path in EXPECTED_SCRIPTS.items():
                if key not in found_scripts:
                    failures.append(f".rbxlx missing {key[0]} '{key[1]}'")
                elif rel_path in luau_texts and found_scripts[key] != luau_texts[rel_path]:
                    failures.append(
                        f".rbxlx embedded source for {key[1]} differs from {rel_path}"
                    )
        except ET.ParseError as exc:
            failures.append(f"XML parse error in {RBXLX_PATH.name}: {exc}")

    if failures:
        print("VERIFICATION FAILED:")
        for err in failures:
            print(f"  - {err}")
        return 1

    print("ALL ROBLOX VERIFICATION CHECKS PASSED:")
    print(f"  - Validated default.project.json")
    print(f"  - Validated {len(EXPECTED_SCRIPTS)}/6 Luau scripts (balanced blocks, no deprecated APIs)")
    print(
        f"  - Validated {len(EXPECTED_COUNTRIES)}/6 countries, {len(spot_entries)} regional spots, {len(expected_models)}/27 real siren models, {len(expected_landmarks)}/32 iconic landmarks, and {len(remote_keys)} RemoteEvents"
    )
    print(f"  - Validated WorldSirenTornado.rbxlx XML schema and byte-exact script embedding")
    return 0


if __name__ == "__main__":
    sys.exit(main())
