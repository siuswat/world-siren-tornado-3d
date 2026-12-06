#!/usr/bin/env python3
"""Generate WorldSirenTornado.rbxlx (Roblox XML v4) from src/ Luau files."""

from pathlib import Path
from xml.sax.saxutils import escape


ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "src"
OUT_PATH = ROOT / "WorldSirenTornado.rbxlx"


class RefGen:
    def __init__(self) -> None:
        self.counter = 0

    def next(self) -> str:
        self.counter += 1
        return f"RBX{self.counter:06d}"


def wrap_cdata(source: str) -> str:
    safe = source.replace("]]>", "]]]]><![CDATA[>")
    return f"<![CDATA[{safe}]]>"


def read_luau(rel_path: str) -> str:
    return (SRC_DIR / rel_path).read_text(encoding="utf-8")


def script_item(
    refs: RefGen,
    class_name: str,
    name: str,
    source: str,
    include_disabled: bool = True,
) -> str:
    disabled_prop = (
        '\n\t\t\t\t<bool name="Disabled">false</bool>'
        if include_disabled
        else ""
    )
    return (
        f'\t\t<Item class="{class_name}" referent="{refs.next()}">\n'
        f"\t\t\t<Properties>\n"
        f'\t\t\t\t<string name="Name">{escape(name)}</string>'
        f"{disabled_prop}\n"
        f'\t\t\t\t<ProtectedString name="Source">{wrap_cdata(source)}</ProtectedString>\n'
        f"\t\t\t</Properties>\n"
        f"\t\t</Item>"
    )


def build_rbxlx() -> str:
    refs = RefGen()

    siren_config_src = read_luau("ReplicatedStorage/SirenConfig.luau")
    world_builder_src = read_luau("ServerScriptService/WorldBuilder.server.luau")
    siren_manager_src = read_luau("ServerScriptService/SirenManager.server.luau")
    tornado_manager_src = read_luau("ServerScriptService/TornadoManager.server.luau")
    siren_audio_src = read_luau(
        "StarterPlayer/StarterPlayerScripts/SirenAudioClient.client.luau"
    )
    game_controller_src = read_luau(
        "StarterPlayer/StarterPlayerScripts/GameController.client.luau"
    )

    xml_parts = [
        '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" '
        'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
        'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" '
        'version="4">',
        "\t<External>null</External>",
        "\t<External>nil</External>",
        f'\t<Item class="Workspace" referent="{refs.next()}">',
        "\t\t<Properties>",
        '\t\t\t<string name="Name">Workspace</string>',
        '\t\t\t<bool name="FilteringEnabled">true</bool>',
        "\t\t</Properties>",
        f'\t\t<Item class="Part" referent="{refs.next()}">',
        "\t\t\t<Properties>",
        '\t\t\t\t<string name="Name">Baseplate</string>',
        '\t\t\t\t<bool name="Anchored">true</bool>',
        '\t\t\t\t<bool name="Locked">true</bool>',
        '\t\t\t\t<Color3 name="Color3"><R>0.28</R><G>0.36</G><B>0.29</B></Color3>',
        '\t\t\t\t<CoordinateFrame name="CFrame"><X>0</X><Y>-3</Y><Z>0</Z>'
        "<R00>1</R00><R01>0</R01><R02>0</R02>"
        "<R10>0</R10><R11>1</R11><R12>0</R12>"
        "<R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame>",
        '\t\t\t\t<Vector3 name="size"><X>680</X><Y>6</Y><Z>680</Z></Vector3>',
        "\t\t\t</Properties>",
        "\t\t</Item>",
        f'\t\t<Item class="SpawnLocation" referent="{refs.next()}">',
        "\t\t\t<Properties>",
        '\t\t\t\t<string name="Name">SpawnLocation</string>',
        '\t\t\t\t<bool name="Anchored">true</bool>',
        '\t\t\t\t<int name="Duration">0</int>',
        '\t\t\t\t<CoordinateFrame name="CFrame"><X>0</X><Y>0.7</Y><Z>16</Z>'
        "<R00>1</R00><R01>0</R01><R02>0</R02>"
        "<R10>0</R10><R11>1</R11><R12>0</R12>"
        "<R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame>",
        '\t\t\t\t<Vector3 name="size"><X>12</X><Y>1</Y><Z>12</Z></Vector3>',
        "\t\t\t</Properties>",
        "\t\t</Item>",
        "\t</Item>",
        f'\t<Item class="SoundService" referent="{refs.next()}">',
        "\t\t<Properties>",
        '\t\t\t<string name="Name">SoundService</string>',
        "\t\t</Properties>",
        "\t</Item>",
        f'\t<Item class="Lighting" referent="{refs.next()}">',
        "\t\t<Properties>",
        '\t\t\t<string name="Name">Lighting</string>',
        '\t\t\t<Color3 name="Ambient"><R>0.32</R><G>0.35</G><B>0.42</B></Color3>',
        '\t\t\t<float name="Brightness">2</float>',
        '\t\t\t<Color3 name="OutdoorAmbient"><R>0.42</R><G>0.46</G><B>0.52</B></Color3>',
        '\t\t\t<string name="TimeOfDay">16:30:00</string>',
        "\t\t</Properties>",
        "\t</Item>",
        f'\t<Item class="ReplicatedStorage" referent="{refs.next()}">',
        "\t\t<Properties>",
        '\t\t\t<string name="Name">ReplicatedStorage</string>',
        "\t\t</Properties>",
        script_item(
            refs, "ModuleScript", "SirenConfig", siren_config_src, include_disabled=False
        ),
        "\t</Item>",
        f'\t<Item class="ServerScriptService" referent="{refs.next()}">',
        "\t\t<Properties>",
        '\t\t\t<string name="Name">ServerScriptService</string>',
        "\t\t</Properties>",
        script_item(refs, "Script", "WorldBuilder", world_builder_src),
        script_item(refs, "Script", "SirenManager", siren_manager_src),
        script_item(refs, "Script", "TornadoManager", tornado_manager_src),
        "\t</Item>",
        f'\t<Item class="ServerStorage" referent="{refs.next()}">',
        "\t\t<Properties>",
        '\t\t\t<string name="Name">ServerStorage</string>',
        "\t\t</Properties>",
        "\t</Item>",
        f'\t<Item class="StarterGui" referent="{refs.next()}">',
        "\t\t<Properties>",
        '\t\t\t<string name="Name">StarterGui</string>',
        "\t\t</Properties>",
        "\t</Item>",
        f'\t<Item class="StarterPlayer" referent="{refs.next()}">',
        "\t\t<Properties>",
        '\t\t\t<string name="Name">StarterPlayer</string>',
        "\t\t</Properties>",
        f'\t\t<Item class="StarterPlayerScripts" referent="{refs.next()}">',
        "\t\t\t<Properties>",
        '\t\t\t\t<string name="Name">StarterPlayerScripts</string>',
        "\t\t\t</Properties>",
        script_item(refs, "LocalScript", "SirenAudioClient", siren_audio_src),
        script_item(refs, "LocalScript", "GameController", game_controller_src),
        "\t\t</Item>",
        f'\t\t<Item class="StarterCharacterScripts" referent="{refs.next()}">',
        "\t\t\t<Properties>",
        '\t\t\t\t<string name="Name">StarterCharacterScripts</string>',
        "\t\t\t</Properties>",
        "\t\t</Item>",
        "\t</Item>",
        "</roblox>",
        "",
    ]
    return "\n".join(xml_parts)


def main() -> None:
    content = build_rbxlx()
    OUT_PATH.write_text(content, encoding="utf-8")
    print(f"Generated {OUT_PATH} ({len(content)} bytes)")


if __name__ == "__main__":
    main()
