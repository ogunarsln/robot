from pathlib import Path

import trimesh


SOURCE = Path("Ekran/ui/models/m20ia35m")
TARGET = Path("Ekran/ui/models/m20ia35m_lod")
TARGET_RATIO = 0.25


def main() -> None:
    TARGET.mkdir(parents=True, exist_ok=True)
    source_faces = 0
    target_faces = 0
    for source in sorted(SOURCE.glob("*.stl")):
        mesh = trimesh.load_mesh(source, file_type="stl", process=True)
        before = len(mesh.faces)
        wanted = max(80, int(before * TARGET_RATIO))
        if before > wanted:
            mesh = mesh.simplify_quadric_decimation(face_count=wanted)
        destination = TARGET / source.name
        mesh.export(destination, file_type="stl")
        after = len(mesh.faces)
        source_faces += before
        target_faces += after
        print(f"{source.name}: {before} -> {after}")
    print(f"TOTAL: {source_faces} -> {target_faces}")


if __name__ == "__main__":
    main()
