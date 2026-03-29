#!/usr/bin/env python3
"""Generate a valid Xcode project for LingoPal with UI Test target"""

import os
import uuid
from pathlib import Path

def generate_uuid():
    """Generate a 24-character hex UUID for Xcode"""
    return uuid.uuid4().hex[:24].upper()

def collect_swift_files(base_path, exclude_dirs=None):
    """Collect all Swift files from the project"""
    if exclude_dirs is None:
        exclude_dirs = ['LingoPalUITests', '.build', 'build', 'DerivedData']
    swift_files = []
    for root, dirs, files in os.walk(base_path):
        # Skip excluded directories
        dirs[:] = [d for d in dirs if d not in exclude_dirs and not d.endswith('.xcodeproj')]
        for f in files:
            if f.endswith('.swift'):
                rel_path = os.path.relpath(os.path.join(root, f), base_path)
                swift_files.append(rel_path)
    return sorted(swift_files)

def collect_ui_test_files(base_path):
    """Collect UI test Swift files"""
    test_dir = base_path / "LingoPalUITests"
    test_files = []
    if test_dir.exists():
        for f in test_dir.glob("*.swift"):
            rel_path = os.path.relpath(f, base_path)
            test_files.append(rel_path)
    return sorted(test_files)

def main():
    base_path = Path(__file__).parent
    proj_path = base_path / "LingoPal.xcodeproj"
    proj_path.mkdir(exist_ok=True)

    # Collect source files
    swift_files = collect_swift_files(base_path)
    ui_test_files = collect_ui_test_files(base_path)

    # Generate UUIDs for main target
    project_uuid = generate_uuid()
    main_group_uuid = generate_uuid()
    products_group_uuid = generate_uuid()
    app_product_uuid = generate_uuid()
    target_uuid = generate_uuid()
    build_config_list_project = generate_uuid()
    build_config_list_target = generate_uuid()
    debug_config_project = generate_uuid()
    release_config_project = generate_uuid()
    debug_config_target = generate_uuid()
    release_config_target = generate_uuid()
    sources_build_phase = generate_uuid()
    resources_build_phase = generate_uuid()
    frameworks_build_phase = generate_uuid()
    assets_uuid = generate_uuid()
    assets_build = generate_uuid()

    # Generate UUIDs for UI test target
    ui_test_target_uuid = generate_uuid()
    ui_test_product_uuid = generate_uuid()
    ui_test_group_uuid = generate_uuid()
    ui_test_build_config_list = generate_uuid()
    ui_test_debug_config = generate_uuid()
    ui_test_release_config = generate_uuid()
    ui_test_sources_phase = generate_uuid()
    ui_test_frameworks_phase = generate_uuid()
    ui_test_dependency_uuid = generate_uuid()
    ui_test_proxy_uuid = generate_uuid()

    # File references
    file_refs = {}
    build_files = {}
    for f in swift_files:
        file_refs[f] = generate_uuid()
        build_files[f] = generate_uuid()

    # UI Test file references
    ui_test_file_refs = {}
    ui_test_build_files = {}
    for f in ui_test_files:
        ui_test_file_refs[f] = generate_uuid()
        ui_test_build_files[f] = generate_uuid()

    # Build the pbxproj content
    pbxproj = f"""// !$*UTF8*$!
{{
    archiveVersion = 1;
    classes = {{
    }};
    objectVersion = 56;
    objects = {{

/* Begin PBXBuildFile section */
"""

    # Add build files for Swift sources
    for f, bf_uuid in build_files.items():
        fr_uuid = file_refs[f]
        pbxproj += f'\t\t{bf_uuid} /* {os.path.basename(f)} in Sources */ = {{isa = PBXBuildFile; fileRef = {fr_uuid} /* {os.path.basename(f)} */; }};\n'

    # Add build files for UI Test sources
    for f, bf_uuid in ui_test_build_files.items():
        fr_uuid = ui_test_file_refs[f]
        pbxproj += f'\t\t{bf_uuid} /* {os.path.basename(f)} in Sources */ = {{isa = PBXBuildFile; fileRef = {fr_uuid} /* {os.path.basename(f)} */; }};\n'

    # Add assets
    pbxproj += f'\t\t{assets_build} /* Assets.xcassets in Resources */ = {{isa = PBXBuildFile; fileRef = {assets_uuid} /* Assets.xcassets */; }};\n'

    pbxproj += """/* End PBXBuildFile section */

/* Begin PBXContainerItemProxy section */
"""
    pbxproj += f"""\t\t{ui_test_proxy_uuid} /* PBXContainerItemProxy */ = {{
\t\t\tisa = PBXContainerItemProxy;
\t\t\tcontainerPortal = {project_uuid} /* Project object */;
\t\t\tproxyType = 1;
\t\t\tremoteGlobalIDString = {target_uuid};
\t\t\tremoteInfo = LingoPal;
\t\t}};
/* End PBXContainerItemProxy section */

/* Begin PBXFileReference section */
"""

    # App product
    pbxproj += f'\t\t{app_product_uuid} /* LingoPal.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = LingoPal.app; sourceTree = BUILT_PRODUCTS_DIR; }};\n'

    # UI Test product
    pbxproj += f'\t\t{ui_test_product_uuid} /* LingoPalUITests.xctest */ = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = LingoPalUITests.xctest; sourceTree = BUILT_PRODUCTS_DIR; }};\n'

    # Swift files
    for f, fr_uuid in file_refs.items():
        pbxproj += f'\t\t{fr_uuid} /* {os.path.basename(f)} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = "{f}"; sourceTree = "<group>"; }};\n'

    # UI Test files - path is just the filename since they're in a group with a path
    for f, fr_uuid in ui_test_file_refs.items():
        filename = os.path.basename(f)
        pbxproj += f'\t\t{fr_uuid} /* {filename} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = "{filename}"; sourceTree = "<group>"; }};\n'

    # Assets
    pbxproj += f'\t\t{assets_uuid} /* Assets.xcassets */ = {{isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; path = "Resources/Assets.xcassets"; sourceTree = "<group>"; }};\n'

    pbxproj += f"""/* End PBXFileReference section */

/* Begin PBXFrameworksBuildPhase section */
\t\t{frameworks_build_phase} /* Frameworks */ = {{
\t\t\tisa = PBXFrameworksBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
\t\t{ui_test_frameworks_phase} /* Frameworks */ = {{
\t\t\tisa = PBXFrameworksBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
/* End PBXFrameworksBuildPhase section */

/* Begin PBXGroup section */
\t\t{main_group_uuid} = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
"""

    # Add file references to main group
    for f, fr_uuid in file_refs.items():
        pbxproj += f'\t\t\t\t{fr_uuid} /* {os.path.basename(f)} */,\n'

    pbxproj += f"""\t\t\t\t{assets_uuid} /* Assets.xcassets */,
\t\t\t\t{ui_test_group_uuid} /* LingoPalUITests */,
\t\t\t\t{products_group_uuid} /* Products */,
\t\t\t);
\t\t\tsourceTree = "<group>";
\t\t}};
\t\t{products_group_uuid} /* Products */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\t{app_product_uuid} /* LingoPal.app */,
\t\t\t\t{ui_test_product_uuid} /* LingoPalUITests.xctest */,
\t\t\t);
\t\t\tname = Products;
\t\t\tsourceTree = "<group>";
\t\t}};
\t\t{ui_test_group_uuid} /* LingoPalUITests */ = {{
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
"""

    for f, fr_uuid in ui_test_file_refs.items():
        pbxproj += f'\t\t\t\t{fr_uuid} /* {os.path.basename(f)} */,\n'

    pbxproj += f"""\t\t\t);
\t\t\tpath = LingoPalUITests;
\t\t\tsourceTree = "<group>";
\t\t}};
/* End PBXGroup section */

/* Begin PBXNativeTarget section */
\t\t{target_uuid} /* LingoPal */ = {{
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = {build_config_list_target} /* Build configuration list for PBXNativeTarget "LingoPal" */;
\t\t\tbuildPhases = (
\t\t\t\t{sources_build_phase} /* Sources */,
\t\t\t\t{frameworks_build_phase} /* Frameworks */,
\t\t\t\t{resources_build_phase} /* Resources */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t);
\t\t\tname = LingoPal;
\t\t\tproductName = LingoPal;
\t\t\tproductReference = {app_product_uuid} /* LingoPal.app */;
\t\t\tproductType = "com.apple.product-type.application";
\t\t}};
\t\t{ui_test_target_uuid} /* LingoPalUITests */ = {{
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = {ui_test_build_config_list} /* Build configuration list for PBXNativeTarget "LingoPalUITests" */;
\t\t\tbuildPhases = (
\t\t\t\t{ui_test_sources_phase} /* Sources */,
\t\t\t\t{ui_test_frameworks_phase} /* Frameworks */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t\t{ui_test_dependency_uuid} /* PBXTargetDependency */,
\t\t\t);
\t\t\tname = LingoPalUITests;
\t\t\tproductName = LingoPalUITests;
\t\t\tproductReference = {ui_test_product_uuid} /* LingoPalUITests.xctest */;
\t\t\tproductType = "com.apple.product-type.bundle.ui-testing";
\t\t}};
/* End PBXNativeTarget section */

/* Begin PBXProject section */
\t\t{project_uuid} /* Project object */ = {{
\t\t\tisa = PBXProject;
\t\t\tattributes = {{
\t\t\t\tBuildIndependentTargetsInParallel = 1;
\t\t\t\tLastSwiftUpdateCheck = 1500;
\t\t\t\tLastUpgradeCheck = 1500;
\t\t\t}};
\t\t\tbuildConfigurationList = {build_config_list_project} /* Build configuration list for PBXProject "LingoPal" */;
\t\t\tcompatibilityVersion = "Xcode 14.0";
\t\t\tdevelopmentRegion = en;
\t\t\thasScannedForEncodings = 0;
\t\t\tknownRegions = (
\t\t\t\ten,
\t\t\t\tBase,
\t\t\t);
\t\t\tmainGroup = {main_group_uuid};
\t\t\tproductRefGroup = {products_group_uuid} /* Products */;
\t\t\tprojectDirPath = "";
\t\t\tprojectRoot = "";
\t\t\ttargets = (
\t\t\t\t{target_uuid} /* LingoPal */,
\t\t\t\t{ui_test_target_uuid} /* LingoPalUITests */,
\t\t\t);
\t\t}};
/* End PBXProject section */

/* Begin PBXResourcesBuildPhase section */
\t\t{resources_build_phase} /* Resources */ = {{
\t\t\tisa = PBXResourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t\t{assets_build} /* Assets.xcassets in Resources */,
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
/* End PBXResourcesBuildPhase section */

/* Begin PBXSourcesBuildPhase section */
\t\t{sources_build_phase} /* Sources */ = {{
\t\t\tisa = PBXSourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
"""

    for f, bf_uuid in build_files.items():
        pbxproj += f'\t\t\t\t{bf_uuid} /* {os.path.basename(f)} in Sources */,\n'

    pbxproj += f"""\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
\t\t{ui_test_sources_phase} /* Sources */ = {{
\t\t\tisa = PBXSourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
"""

    for f, bf_uuid in ui_test_build_files.items():
        pbxproj += f'\t\t\t\t{bf_uuid} /* {os.path.basename(f)} in Sources */,\n'

    pbxproj += f"""\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t}};
/* End PBXSourcesBuildPhase section */

/* Begin PBXTargetDependency section */
\t\t{ui_test_dependency_uuid} /* PBXTargetDependency */ = {{
\t\t\tisa = PBXTargetDependency;
\t\t\ttarget = {target_uuid} /* LingoPal */;
\t\t\ttargetProxy = {ui_test_proxy_uuid} /* PBXContainerItemProxy */;
\t\t}};
/* End PBXTargetDependency section */

/* Begin XCBuildConfiguration section */
\t\t{debug_config_project} /* Debug */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;
\t\t\t\tCOPY_PHASE_STRIP = NO;
\t\t\t\tDEBUG_INFORMATION_FORMAT = dwarf;
\t\t\t\tENABLE_STRICT_OBJC_MSGSEND = YES;
\t\t\t\tENABLE_TESTABILITY = YES;
\t\t\t\tGCC_OPTIMIZATION_LEVEL = 0;
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;
\t\t\t\tMTL_ENABLE_DEBUG_INFO = INCLUDE_SOURCE;
\t\t\t\tONLY_ACTIVE_ARCH = YES;
\t\t\t\tSDKROOT = iphoneos;
\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;
\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = "-Onone";
\t\t\t}};
\t\t\tname = Debug;
\t\t}};
\t\t{release_config_project} /* Release */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;
\t\t\t\tCOPY_PHASE_STRIP = NO;
\t\t\t\tDEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";
\t\t\t\tENABLE_NS_ASSERTIONS = NO;
\t\t\t\tENABLE_STRICT_OBJC_MSGSEND = YES;
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;
\t\t\t\tMTL_ENABLE_DEBUG_INFO = NO;
\t\t\t\tSDKROOT = iphoneos;
\t\t\t\tSWIFT_COMPILATION_MODE = wholemodule;
\t\t\t\tVALIDATE_PRODUCT = YES;
\t\t\t}};
\t\t\tname = Release;
\t\t}};
\t\t{debug_config_target} /* Debug */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = 1;
\t\t\t\tGENERATE_INFOPLIST_FILE = YES;
\t\t\t\tINFOPLIST_KEY_CFBundleDisplayName = LingoPal;
\t\t\t\tINFOPLIST_KEY_LSApplicationCategoryType = "public.app-category.education";
\t\t\t\tINFOPLIST_KEY_NSCameraUsageDescription = "Camera for conversation practice";
\t\t\t\tINFOPLIST_KEY_NSMicrophoneUsageDescription = "Microphone for voice input";
\t\t\t\tINFOPLIST_KEY_NSSpeechRecognitionUsageDescription = "Speech recognition for learning";
\t\t\t\tINFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES;
\t\t\t\tINFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents = YES;
\t\t\t\tINFOPLIST_KEY_UILaunchScreen_Generation = YES;
\t\t\t\tINFOPLIST_KEY_UISupportedInterfaceOrientations = UIInterfaceOrientationPortrait;
\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (
\t\t\t\t\t"$(inherited)",
\t\t\t\t\t"@executable_path/Frameworks",
\t\t\t\t);
\t\t\t\tMARKETING_VERSION = 1.0.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.lingopal.app;
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tSUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";
\t\t\t}};
\t\t\tname = Debug;
\t\t}};
\t\t{release_config_target} /* Release */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = 1;
\t\t\t\tGENERATE_INFOPLIST_FILE = YES;
\t\t\t\tINFOPLIST_KEY_CFBundleDisplayName = LingoPal;
\t\t\t\tINFOPLIST_KEY_LSApplicationCategoryType = "public.app-category.education";
\t\t\t\tINFOPLIST_KEY_NSCameraUsageDescription = "Camera for conversation practice";
\t\t\t\tINFOPLIST_KEY_NSMicrophoneUsageDescription = "Microphone for voice input";
\t\t\t\tINFOPLIST_KEY_NSSpeechRecognitionUsageDescription = "Speech recognition for learning";
\t\t\t\tINFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES;
\t\t\t\tINFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents = YES;
\t\t\t\tINFOPLIST_KEY_UILaunchScreen_Generation = YES;
\t\t\t\tINFOPLIST_KEY_UISupportedInterfaceOrientations = UIInterfaceOrientationPortrait;
\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (
\t\t\t\t\t"$(inherited)",
\t\t\t\t\t"@executable_path/Frameworks",
\t\t\t\t);
\t\t\t\tMARKETING_VERSION = 1.0.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.lingopal.app;
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tSUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";
\t\t\t}};
\t\t\tname = Release;
\t\t}};
\t\t{ui_test_debug_config} /* Debug */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = 1;
\t\t\t\tGENERATE_INFOPLIST_FILE = YES;
\t\t\t\tMARKETING_VERSION = 1.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.lingopal.app.uitests;
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tSUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
\t\t\t\tSWIFT_EMIT_LOC_STRINGS = NO;
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";
\t\t\t\tTEST_TARGET_NAME = LingoPal;
\t\t\t}};
\t\t\tname = Debug;
\t\t}};
\t\t{ui_test_release_config} /* Release */ = {{
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {{
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = 1;
\t\t\t\tGENERATE_INFOPLIST_FILE = YES;
\t\t\t\tMARKETING_VERSION = 1.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.lingopal.app.uitests;
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tSUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
\t\t\t\tSWIFT_EMIT_LOC_STRINGS = NO;
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";
\t\t\t\tTEST_TARGET_NAME = LingoPal;
\t\t\t}};
\t\t\tname = Release;
\t\t}};
/* End XCBuildConfiguration section */

/* Begin XCConfigurationList section */
\t\t{build_config_list_project} /* Build configuration list for PBXProject "LingoPal" */ = {{
\t\t\tisa = XCConfigurationList;
\t\t\tbuildConfigurations = (
\t\t\t\t{debug_config_project} /* Debug */,
\t\t\t\t{release_config_project} /* Release */,
\t\t\t);
\t\t\tdefaultConfigurationIsVisible = 0;
\t\t\tdefaultConfigurationName = Release;
\t\t}};
\t\t{build_config_list_target} /* Build configuration list for PBXNativeTarget "LingoPal" */ = {{
\t\t\tisa = XCConfigurationList;
\t\t\tbuildConfigurations = (
\t\t\t\t{debug_config_target} /* Debug */,
\t\t\t\t{release_config_target} /* Release */,
\t\t\t);
\t\t\tdefaultConfigurationIsVisible = 0;
\t\t\tdefaultConfigurationName = Release;
\t\t}};
\t\t{ui_test_build_config_list} /* Build configuration list for PBXNativeTarget "LingoPalUITests" */ = {{
\t\t\tisa = XCConfigurationList;
\t\t\tbuildConfigurations = (
\t\t\t\t{ui_test_debug_config} /* Debug */,
\t\t\t\t{ui_test_release_config} /* Release */,
\t\t\t);
\t\t\tdefaultConfigurationIsVisible = 0;
\t\t\tdefaultConfigurationName = Release;
\t\t}};
/* End XCConfigurationList section */
\t}};
\trootObject = {project_uuid} /* Project object */;
}}
"""

    # Write the project file
    pbxproj_path = proj_path / "project.pbxproj"
    with open(pbxproj_path, 'w') as f:
        f.write(pbxproj)

    print(f"✅ Generated Xcode project with {len(swift_files)} Swift files")
    print(f"✅ Added UI Test target with {len(ui_test_files)} test files")
    print(f"📁 Project location: {proj_path}")

if __name__ == "__main__":
    main()
