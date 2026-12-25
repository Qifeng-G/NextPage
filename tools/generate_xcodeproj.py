#!/usr/bin/env python3
"""Generate NextPage.xcodeproj from the sources in NextPage/ without any external tool.

Run from anywhere:  python3 tools/generate_xcodeproj.py
Re-run after adding/removing source files in NextPage/.
"""
import hashlib
import os
import plistlib
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
APP_SOURCES_DIR = os.path.join(ROOT, "NextPage")
PROJECT_DIR = os.path.join(ROOT, "NextPage.xcodeproj")

APP_NAME = "NextPage"
BUNDLE_ID = "com.qifeng.NextPage"
DEPLOYMENT_TARGET = "18.0"


def uid(seed):
    """Deterministic 24-hex-char object id derived from a label."""
    return hashlib.md5(seed.encode()).hexdigest()[:24].upper()


def build_pbxproj(sources):
    ids = {
        "project": uid("project"),
        "main_group": uid("maingroup"),
        "app_group": uid("appgroup"),
        "products_group": uid("productsgroup"),
        "target": uid("target"),
        "sources": uid("sources"),
        "frameworks": uid("frameworks"),
        "resources": uid("resources"),
        "product_ref": uid("productref"),
        "package_ref": uid("packageref"),
        "package_dep": uid("packagedep"),
        "package_build_file": uid("packagebuildfile"),
        "proj_config_list": uid("projconfiglist"),
        "target_config_list": uid("targetconfiglist"),
        "proj_debug": uid("proj-debug"),
        "proj_release": uid("proj-release"),
        "target_debug": uid("target-debug"),
        "target_release": uid("target-release"),
    }

    objects = {}

    for src in sources:
        file_ref = uid("fileref:" + src)
        objects[uid("buildfile:" + src)] = {
            "isa": "PBXBuildFile",
            "fileRef": file_ref,
            "settings": {"ATTRIBUTES": []},
        }
        objects[file_ref] = {
            "isa": "PBXFileReference",
            "lastKnownFileType": "sourcecode.swift",
            "path": src,
            "sourceTree": "<group>",
        }

    objects[ids["package_build_file"]] = {
        "isa": "PBXBuildFile",
        "productRef": ids["package_dep"],
    }
    objects[ids["product_ref"]] = {
        "isa": "PBXFileReference",
        "explicitFileType": "wrapper.application",
        "includeInIndex": 0,
        "path": APP_NAME + ".app",
        "sourceTree": "BUILT_PRODUCTS_DIR",
    }
    objects[ids["frameworks"]] = {
        "isa": "PBXFrameworksBuildPhase",
        "buildActionMask": 2147483647,
        "files": [ids["package_build_file"]],
        "runOnlyForDeploymentPostprocessing": 0,
    }
    objects[ids["resources"]] = {
        "isa": "PBXResourcesBuildPhase",
        "buildActionMask": 2147483647,
        "files": [],
        "runOnlyForDeploymentPostprocessing": 0,
    }
    objects[ids["sources"]] = {
        "isa": "PBXSourcesBuildPhase",
        "buildActionMask": 2147483647,
        "files": [uid("buildfile:" + s) for s in sources],
        "runOnlyForDeploymentPostprocessing": 0,
    }
    objects[ids["products_group"]] = {
        "isa": "PBXGroup",
        "children": [ids["product_ref"]],
        "name": "Products",
        "sourceTree": "<group>",
    }
    objects[ids["app_group"]] = {
        "isa": "PBXGroup",
        "children": [uid("fileref:" + s) for s in sources],
        "path": APP_NAME,
        "sourceTree": "<group>",
    }
    objects[ids["main_group"]] = {
        "isa": "PBXGroup",
        "children": [ids["app_group"], ids["products_group"]],
        "sourceTree": "<group>",
    }
    objects[ids["package_ref"]] = {
        "isa": "XCLocalSwiftPackageReference",
        "relativePath": ".",
    }
    objects[ids["package_dep"]] = {
        "isa": "XCSwiftPackageProductDependency",
        "package": ids["package_ref"],
        "productName": "NextPageCore",
    }
    objects[ids["target"]] = {
        "isa": "PBXNativeTarget",
        "buildConfigurationList": ids["target_config_list"],
        "buildPhases": [ids["sources"], ids["frameworks"], ids["resources"]],
        "buildRules": [],
        "dependencies": [],
        "name": APP_NAME,
        "packageProductDependencies": [ids["package_dep"]],
        "productName": APP_NAME,
        "productReference": ids["product_ref"],
        "productType": "com.apple.product-type.application",
    }
    objects[ids["project"]] = {
        "isa": "PBXProject",
        "attributes": {
            "BuildIndependentTargetsInParallel": 1,
            "LastUpgradeCheck": 2700,
            "TargetAttributes": {ids["target"]: {"CreatedOnToolsVersion": "27.3"}},
        },
        "buildConfigurationList": ids["proj_config_list"],
        "compatibilityVersion": "Xcode 15.0",
        "developmentRegion": "en",
        "hasScannedForEncodings": 0,
        "knownRegions": ["en", "Base"],
        "mainGroup": ids["main_group"],
        "packageReferences": [ids["package_ref"]],
        "productRefGroup": ids["products_group"],
        "projectDirPath": "",
        "projectRoot": "",
        "targets": [ids["target"]],
    }

    common_target = {
        "CODE_SIGN_STYLE": "Automatic",
        "CURRENT_PROJECT_VERSION": 1,
        "DEVELOPMENT_TEAM": "",
        "ENABLE_PREVIEWS": True,
        "GENERATE_INFOPLIST_FILE": True,
        "INFOPLIST_KEY_NSCameraUsageDescription":
            "Next Page 用前置摄像头识别努嘴和转头手势，让你在弹琴时免手翻页。"
            "画面只在本机实时处理为表情系数，不保存、不上传任何图像。",
        "INFOPLIST_KEY_UILaunchScreen_Generation": True,
        "INFOPLIST_KEY_UIRequiresFullScreen": True,
        "INFOPLIST_KEY_UISupportedInterfaceOrientations": [
            "UIInterfaceOrientationPortrait",
            "UIInterfaceOrientationPortraitUpsideDown",
            "UIInterfaceOrientationLandscapeLeft",
            "UIInterfaceOrientationLandscapeRight",
        ],
        "IPHONEOS_DEPLOYMENT_TARGET": DEPLOYMENT_TARGET,
        "LD_RUNPATH_SEARCH_PATHS": ["$(inherited)", "@executable_path/Frameworks"],
        "MARKETING_VERSION": "0.1.0",
        "PRODUCT_BUNDLE_IDENTIFIER": BUNDLE_ID,
        "PRODUCT_NAME": "$(TARGET_NAME)",
        "SWIFT_EMIT_LOC_STRINGS": True,
        "SWIFT_VERSION": "5.0",
        "TARGETED_DEVICE_FAMILY": "2",
    }
    objects[ids["target_debug"]] = {
        "isa": "XCBuildConfiguration",
        "buildSettings": {
            **common_target,
            "DEBUG_INFORMATION_FORMAT": "dwarf",
            "ENABLE_TESTABILITY": True,
            "GCC_OPTIMIZATION_LEVEL": 0,
            "ONLY_ACTIVE_ARCH": True,
            "SWIFT_OPTIMIZATION_LEVEL": "-Onone",
        },
        "name": "Debug",
    }
    objects[ids["target_release"]] = {
        "isa": "XCBuildConfiguration",
        "buildSettings": {
            **common_target,
            "DEBUG_INFORMATION_FORMAT": "dwarf-with-dsym",
            "ENABLE_NS_ASSERTIONS": False,
            "SWIFT_COMPILATION_MODE": "wholemodule",
            "SWIFT_OPTIMIZATION_LEVEL": "-O",
        },
        "name": "Release",
    }
    objects[ids["target_config_list"]] = {
        "isa": "XCConfigurationList",
        "buildConfigurations": [ids["target_debug"], ids["target_release"]],
        "defaultConfigurationIsVisible": 0,
        "defaultConfigurationName": "Release",
    }

    common_project = {
        "ALWAYS_SEARCH_USER_PATHS": False,
        "CLANG_ENABLE_MODULES": True,
        "CLANG_ENABLE_OBJC_ARC": True,
        "ENABLE_STRICT_OBJC_MSGSEND": True,
        "IPHONEOS_DEPLOYMENT_TARGET": DEPLOYMENT_TARGET,
        "SDKROOT": "iphoneos",
        "SWIFT_VERSION": "5.0",
    }
    objects[ids["proj_debug"]] = {
        "isa": "XCBuildConfiguration",
        "buildSettings": {**common_project, "ONLY_ACTIVE_ARCH": True, "SWIFT_OPTIMIZATION_LEVEL": "-Onone"},
        "name": "Debug",
    }
    objects[ids["proj_release"]] = {
        "isa": "XCBuildConfiguration",
        "buildSettings": {
            **common_project,
            "DEBUG_INFORMATION_FORMAT": "dwarf-with-dsym",
            "ENABLE_NS_ASSERTIONS": False,
            "SWIFT_COMPILATION_MODE": "wholemodule",
            "SWIFT_OPTIMIZATION_LEVEL": "-O",
        },
        "name": "Release",
    }
    objects[ids["proj_config_list"]] = {
        "isa": "XCConfigurationList",
        "buildConfigurations": [ids["proj_debug"], ids["proj_release"]],
        "defaultConfigurationIsVisible": 0,
        "defaultConfigurationName": "Release",
    }

    return {
        "archiveVersion": 1,
        "classes": {},
        "objectVersion": "56",
        "objects": objects,
        "rootObject": ids["project"],
    }, ids["target"]


SCHEME_XML = """<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "2700"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{target_id}"
               BuildableName = "{app_name}.app"
               BlueprintName = "{app_name}"
               ReferencedContainer = "container:{app_name}.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES">
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{target_id}"
            BuildableName = "{app_name}.app"
            BlueprintName = "{app_name}"
            ReferencedContainer = "container:{app_name}.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{target_id}"
            BuildableName = "{app_name}.app"
            BlueprintName = "{app_name}"
            ReferencedContainer = "container:{app_name}.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
"""


def normalize_settings(value, in_settings=False):
    """Xcode wants YES/NO strings inside buildSettings and integers elsewhere."""
    if isinstance(value, bool):
        return ("YES" if value else "NO") if in_settings else int(value)
    if in_settings and isinstance(value, int):
        return str(value)
    if isinstance(value, dict):
        return {
            k: normalize_settings(v, in_settings or k == "buildSettings")
            for k, v in value.items()
        }
    if isinstance(value, list):
        return [normalize_settings(v, in_settings) for v in value]
    return value


def main():
    sources = sorted(f for f in os.listdir(APP_SOURCES_DIR) if f.endswith(".swift"))
    if not sources:
        sys.exit("No sources found in " + APP_SOURCES_DIR)
    os.makedirs(PROJECT_DIR, exist_ok=True)
    project, target_id = build_pbxproj(sources)
    project = normalize_settings(project)
    with open(os.path.join(PROJECT_DIR, "project.pbxproj"), "wb") as f:
        plistlib.dump(project, f, fmt=plistlib.FMT_XML, sort_keys=False)
    scheme_dir = os.path.join(PROJECT_DIR, "xcshareddata", "xcschemes")
    os.makedirs(scheme_dir, exist_ok=True)
    with open(os.path.join(scheme_dir, APP_NAME + ".xcscheme"), "w") as f:
        f.write(SCHEME_XML.format(target_id=target_id, app_name=APP_NAME))
    print(f"Wrote {PROJECT_DIR} with {len(sources)} sources")


if __name__ == "__main__":
    main()
