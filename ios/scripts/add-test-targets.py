#!/usr/bin/env python3
"""Add FakeStoreTests and FakeStoreUITests targets to the Xcode project."""

import os
import re
import hashlib
import uuid

IOS_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PBXPROJ = os.path.join(IOS_DIR, "FakeStore.xcodeproj", "project.pbxproj")


def gen_id():
    return hashlib.md5(uuid.uuid4().bytes).hexdigest()[:24].upper()


def collect_swift_files(directory):
    files = []
    for root, _, fnames in os.walk(directory):
        for f in sorted(fnames):
            if f.endswith(".swift"):
                full = os.path.join(root, f)
                rel = os.path.relpath(full, IOS_DIR)
                files.append((f, rel))
    return files


def main():
    with open(PBXPROJ, "r") as f:
        content = f.read()

    if "FakeStoreTests" in content and "FakeStoreUITests" in content:
        print("Both test targets already exist. Nothing to do.")
        return

    app_target_id = re.search(r"(\w{24}) /\* FakeStore \*/ = \{isa = PBXNativeTarget.*?productType = \"com\.apple\.product-type\.application\"", content, re.DOTALL)
    if not app_target_id:
        app_target_id = re.search(r"(\w{24}) /\* FakeStore \*/,?\s*\n\s*\);", content)

    target_list_match = re.search(r"targets = \(\s*(\w{24}) /\* FakeStore \*/", content)
    if not target_list_match:
        print("ERROR: Could not find targets list")
        return
    main_target_id = target_list_match.group(1)
    print(f"Found FakeStore target: {main_target_id}")

    product_group_match = re.search(r"productRefGroup = (\w{24})", content)
    product_group_id = product_group_match.group(1) if product_group_match else None

    main_group_match = re.search(r"mainGroup = (\w{24})", content)
    main_group_id = main_group_match.group(1) if main_group_match else None

    config_list_match = re.search(r"buildConfigurationList = (\w{24}) /\* Build configuration list for PBXProject", content)
    project_config_list_id = config_list_match.group(1) if config_list_match else None

    debug_settings_match = re.search(r'/\* Debug \*/ = \{[^}]*isa = XCBuildConfiguration;[^}]*buildSettings = \{(.*?)\};[^}]*name = Debug;', content, re.DOTALL)

    new_build_files = []
    new_file_refs = []
    new_groups = []
    new_targets_entries = []

    def add_target(target_name, bundle_id, test_dir, product_type, is_ui_test=False):
        swift_files = collect_swift_files(test_dir)
        if not swift_files:
            print(f"  No Swift files found in {test_dir}")
            return None

        print(f"\nAdding {target_name} with {len(swift_files)} files...")

        file_ref_ids = {}
        build_file_ids = {}
        sub_groups = {}

        for filename, rel_path in swift_files:
            fref_id = gen_id()
            bf_id = gen_id()
            file_ref_ids[rel_path] = fref_id
            build_file_ids[rel_path] = bf_id

            parts = rel_path.split("/")
            if len(parts) > 2:
                sub_dir = parts[1]
                if sub_dir not in sub_groups:
                    sub_groups[sub_dir] = gen_id()

        target_id = gen_id()
        sources_phase_id = gen_id()
        frameworks_phase_id = gen_id()
        resources_phase_id = gen_id()
        config_list_id = gen_id()
        debug_config_id = gen_id()
        release_config_id = gen_id()
        product_ref_id = gen_id()
        dependency_id = gen_id()
        proxy_id = gen_id()
        group_id = gen_id()

        for rel_path, fref_id in file_ref_ids.items():
            filename = os.path.basename(rel_path)
            new_file_refs.append(
                f'\t\t{fref_id} /* {filename} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {filename}; sourceTree = "<group>"; }};'
            )

        for rel_path, bf_id in build_file_ids.items():
            filename = os.path.basename(rel_path)
            fref_id = file_ref_ids[rel_path]
            new_build_files.append(
                f'\t\t{bf_id} /* {filename} in Sources */ = {{isa = PBXBuildFile; fileRef = {fref_id} /* {filename} */; }};'
            )

        product_file_ref = f'\t\t{product_ref_id} /* {target_name}.xctest */ = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = {target_name}.xctest; sourceTree = BUILT_PRODUCTS_DIR; }};'
        new_file_refs.append(product_file_ref)

        children_by_group = {}
        for rel_path, fref_id in file_ref_ids.items():
            parts = rel_path.split("/")
            filename = os.path.basename(rel_path)
            if len(parts) > 2:
                sub_dir = parts[1]
                children_by_group.setdefault(sub_dir, []).append((fref_id, filename))
            else:
                children_by_group.setdefault("__root__", []).append((fref_id, filename))

        sub_group_entries = []
        root_children = []

        for sub_dir, sg_id in sorted(sub_groups.items()):
            children = children_by_group.get(sub_dir, [])
            children_str = "\n".join(f"\t\t\t\t{fid} /* {fn} */," for fid, fn in children)
            sub_group_entries.append(
                f'\t\t{sg_id} /* {sub_dir} */ = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = (\n{children_str}\n\t\t\t);\n\t\t\tpath = {sub_dir};\n\t\t\tsourceTree = "<group>";\n\t\t}};'
            )
            root_children.append(f"\t\t\t\t{sg_id} /* {sub_dir} */,")

        for fid, fn in children_by_group.get("__root__", []):
            root_children.append(f"\t\t\t\t{fid} /* {fn} */,")

        root_children_str = "\n".join(root_children)
        main_group_entry = f'\t\t{group_id} /* {target_name} */ = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = (\n{root_children_str}\n\t\t\t);\n\t\t\tpath = {target_name};\n\t\t\tsourceTree = "<group>";\n\t\t}};'

        new_groups.append(main_group_entry)
        new_groups.extend(sub_group_entries)

        bf_refs = "\n".join(
            f"\t\t\t\t{bf_id} /* {os.path.basename(rp)} in Sources */,"
            for rp, bf_id in build_file_ids.items()
        )

        sources_phase = f'\t\t{sources_phase_id} /* Sources */ = {{\n\t\t\tisa = PBXSourcesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = (\n{bf_refs}\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}};'
        frameworks_phase = f'\t\t{frameworks_phase_id} /* Frameworks */ = {{\n\t\t\tisa = PBXFrameworksBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = (\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}};'
        resources_phase = f'\t\t{resources_phase_id} /* Resources */ = {{\n\t\t\tisa = PBXResourcesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = (\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}};'

        proxy = f'\t\t{proxy_id} /* PBXContainerItemProxy */ = {{\n\t\t\tisa = PBXContainerItemProxy;\n\t\t\tcontainerPortal = {main_group_match.group(0).split("=")[0].strip().replace("mainGroup", "").strip()} /* Project object */;\n\t\t\tproxyType = 1;\n\t\t\tremoteGlobalIDString = {main_target_id};\n\t\t\tremoteInfo = FakeStore;\n\t\t}};'

        root_project_match = re.search(r"(\w{24}) /\* Project object \*/ = \{isa = PBXProject", content)
        root_project_id = root_project_match.group(1) if root_project_match else "UNKNOWN"

        proxy = f'\t\t{proxy_id} /* PBXContainerItemProxy */ = {{\n\t\t\tisa = PBXContainerItemProxy;\n\t\t\tcontainerPortal = {root_project_id} /* Project object */;\n\t\t\tproxyType = 1;\n\t\t\tremoteGlobalIDString = {main_target_id};\n\t\t\tremoteInfo = FakeStore;\n\t\t}};'

        dep = f'\t\t{dependency_id} /* PBXTargetDependency */ = {{\n\t\t\tisa = PBXTargetDependency;\n\t\t\ttarget = {main_target_id} /* FakeStore */;\n\t\t\ttargetProxy = {proxy_id} /* PBXContainerItemProxy */;\n\t\t}};'

        if is_ui_test:
            test_host_setting = f'TEST_TARGET_NAME = FakeStore;'
            bundle_loader = ""
        else:
            test_host_setting = f'TEST_HOST = "$(BUILT_PRODUCTS_DIR)/FakeStore.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/FakeStore";'
            bundle_loader = f'BUNDLE_LOADER = "$(TEST_HOST)";'

        common_settings = f"""CODE_SIGN_STYLE = Automatic;
\t\t\t\tGENERATE_INFOPLIST_FILE = YES;
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = "{bundle_id}";
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\t{bundle_loader}
\t\t\t\t{test_host_setting}
\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";"""

        debug_config = f'\t\t{debug_config_id} /* Debug */ = {{\n\t\t\tisa = XCBuildConfiguration;\n\t\t\tbuildSettings = {{\n\t\t\t\t{common_settings}\n\t\t\t}};\n\t\t\tname = Debug;\n\t\t}};'
        release_config = f'\t\t{release_config_id} /* Release */ = {{\n\t\t\tisa = XCBuildConfiguration;\n\t\t\tbuildSettings = {{\n\t\t\t\t{common_settings}\n\t\t\t}};\n\t\t\tname = Release;\n\t\t}};'

        config_list = f'\t\t{config_list_id} /* Build configuration list for PBXNativeTarget "{target_name}" */ = {{\n\t\t\tisa = XCConfigurationList;\n\t\t\tbuildConfigurations = (\n\t\t\t\t{debug_config_id} /* Debug */,\n\t\t\t\t{release_config_id} /* Release */,\n\t\t\t);\n\t\t\tdefaultConfigurationIsVisible = 0;\n\t\t\tdefaultConfigurationName = Release;\n\t\t}};'

        native_target = f"""\t\t{target_id} /* {target_name} */ = {{
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = {config_list_id} /* Build configuration list for PBXNativeTarget "{target_name}" */;
\t\t\tbuildPhases = (
\t\t\t\t{sources_phase_id} /* Sources */,
\t\t\t\t{frameworks_phase_id} /* Frameworks */,
\t\t\t\t{resources_phase_id} /* Resources */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t\t{dependency_id} /* PBXTargetDependency */,
\t\t\t);
\t\t\tname = {target_name};
\t\t\tproductName = {target_name};
\t\t\tproductReference = {product_ref_id} /* {target_name}.xctest */;
\t\t\tproductType = "{product_type}";
\t\t}};"""

        new_targets_entries.append({
            "target_id": target_id,
            "target_name": target_name,
            "native_target": native_target,
            "sources_phase": sources_phase,
            "frameworks_phase": frameworks_phase,
            "resources_phase": resources_phase,
            "proxy": proxy,
            "dependency": dep,
            "debug_config": debug_config,
            "release_config": release_config,
            "config_list": config_list,
            "product_ref_id": product_ref_id,
            "group_id": group_id,
        })

        print(f"  Created target {target_name} ({target_id})")
        return target_id

    tests_dir = os.path.join(IOS_DIR, "FakeStoreTests")
    uitests_dir = os.path.join(IOS_DIR, "FakeStoreUITests")

    if "FakeStoreTests" not in content:
        add_target("FakeStoreTests", "com.fakestore.app.tests", tests_dir,
                   "com.apple.product-type.bundle.unit-test", is_ui_test=False)

    if "FakeStoreUITests" not in content:
        add_target("FakeStoreUITests", "com.fakestore.app.uitests", uitests_dir,
                   "com.apple.product-type.bundle.ui-testing", is_ui_test=True)

    # Now inject everything into the pbxproj content

    # 1. Add PBXBuildFile entries
    build_file_marker = "/* End PBXBuildFile section */"
    build_file_insert = "\n".join(new_build_files) + "\n"
    content = content.replace(build_file_marker, build_file_insert + build_file_marker)

    # 2. Add PBXFileReference entries
    file_ref_marker = "/* End PBXFileReference section */"
    file_ref_insert = "\n".join(new_file_refs) + "\n"
    content = content.replace(file_ref_marker, file_ref_insert + file_ref_marker)

    # 3. Add PBXGroup entries
    group_marker = "/* End PBXGroup section */"
    group_insert = "\n".join(new_groups) + "\n"
    content = content.replace(group_marker, group_insert + group_marker)

    # 4. Add groups to main group children
    if main_group_id:
        for entry in new_targets_entries:
            gid = entry["group_id"]
            tname = entry["target_name"]
            insert_line = f"\t\t\t\t{gid} /* {tname} */,"
            main_group_pattern = re.compile(
                rf'({main_group_id} /\* .*? \*/ = \{{\s*isa = PBXGroup;\s*children = \()',
                re.DOTALL
            )
            content = main_group_pattern.sub(rf'\1\n{insert_line}', content, count=1)

    # 5. Add product references to Products group
    if product_group_id:
        for entry in new_targets_entries:
            pid = entry["product_ref_id"]
            tname = entry["target_name"]
            insert_line = f"\t\t\t\t{pid} /* {tname}.xctest */,"
            products_pattern = re.compile(
                rf'({product_group_id} /\* Products \*/ = \{{\s*isa = PBXGroup;\s*children = \()',
                re.DOTALL
            )
            content = products_pattern.sub(rf'\1\n{insert_line}', content, count=1)

    # 6. Add PBXContainerItemProxy entries
    proxy_marker = "/* End PBXContainerItemProxy section */"
    if proxy_marker not in content:
        proxy_section_start = "/* Begin PBXContainerItemProxy section */"
        if proxy_section_start not in content:
            file_ref_end = "/* End PBXFileReference section */"
            proxy_section = "\n/* Begin PBXContainerItemProxy section */\n"
            for entry in new_targets_entries:
                proxy_section += entry["proxy"] + "\n"
            proxy_section += "/* End PBXContainerItemProxy section */\n"
            content = content.replace(file_ref_end, file_ref_end + proxy_section)
        else:
            proxy_insert = "\n".join(e["proxy"] for e in new_targets_entries) + "\n"
            content = content.replace(proxy_marker, proxy_insert + proxy_marker)
    else:
        proxy_insert = "\n".join(e["proxy"] for e in new_targets_entries) + "\n"
        content = content.replace(proxy_marker, proxy_insert + proxy_marker)

    # 7. Add PBXTargetDependency entries
    dep_marker = "/* End PBXTargetDependency section */"
    if dep_marker not in content:
        proxy_end = "/* End PBXContainerItemProxy section */"
        dep_section = "\n/* Begin PBXTargetDependency section */\n"
        for entry in new_targets_entries:
            dep_section += entry["dependency"] + "\n"
        dep_section += "/* End PBXTargetDependency section */\n"
        content = content.replace(proxy_end, proxy_end + dep_section)
    else:
        dep_insert = "\n".join(e["dependency"] for e in new_targets_entries) + "\n"
        content = content.replace(dep_marker, dep_insert + dep_marker)

    # 8. Add PBXSourcesBuildPhase entries
    sources_marker = "/* End PBXSourcesBuildPhase section */"
    sources_insert = "\n".join(e["sources_phase"] for e in new_targets_entries) + "\n"
    content = content.replace(sources_marker, sources_insert + sources_marker)

    # 9. Add PBXFrameworksBuildPhase entries
    fw_marker = "/* End PBXFrameworksBuildPhase section */"
    fw_insert = "\n".join(e["frameworks_phase"] for e in new_targets_entries) + "\n"
    content = content.replace(fw_marker, fw_insert + fw_marker)

    # 10. Add PBXResourcesBuildPhase entries
    res_marker = "/* End PBXResourcesBuildPhase section */"
    if res_marker not in content:
        fw_end = "/* End PBXFrameworksBuildPhase section */"
        res_section = "\n/* Begin PBXResourcesBuildPhase section */\n"
        for entry in new_targets_entries:
            res_section += entry["resources_phase"] + "\n"
        res_section += "/* End PBXResourcesBuildPhase section */\n"
        content = content.replace(fw_end, fw_end + res_section)
    else:
        res_insert = "\n".join(e["resources_phase"] for e in new_targets_entries) + "\n"
        content = content.replace(res_marker, res_insert + res_marker)

    # 11. Add PBXNativeTarget entries
    native_marker = "/* End PBXNativeTarget section */"
    native_insert = "\n".join(e["native_target"] for e in new_targets_entries) + "\n"
    content = content.replace(native_marker, native_insert + native_marker)

    # 12. Add targets to project targets list
    targets_pattern = re.compile(r'(targets = \([^)]*' + main_target_id + r' /\* FakeStore \*/,?)')
    for entry in new_targets_entries:
        tid = entry["target_id"]
        tname = entry["target_name"]
        content = targets_pattern.sub(rf'\1\n\t\t\t\t{tid} /* {tname} */,', content, count=1)
        targets_pattern = re.compile(r'(targets = \([^)]*' + tid + r' /\* ' + tname + r' \*/,?)')

    # 13. Add XCBuildConfiguration entries
    config_marker = "/* End XCBuildConfiguration section */"
    config_insert = "\n".join(
        e["debug_config"] + "\n" + e["release_config"]
        for e in new_targets_entries
    ) + "\n"
    content = content.replace(config_marker, config_insert + config_marker)

    # 14. Add XCConfigurationList entries
    config_list_marker = "/* End XCConfigurationList section */"
    config_list_insert = "\n".join(e["config_list"] for e in new_targets_entries) + "\n"
    content = content.replace(config_list_marker, config_list_insert + config_list_marker)

    with open(PBXPROJ, "w") as f:
        f.write(content)

    print(f"\nProject saved. Added {len(new_targets_entries)} test target(s).")
    print("You can now run: xcodebuild test -scheme FakeStore -destination 'platform=iOS Simulator,name=iPhone 16'")


if __name__ == "__main__":
    main()
