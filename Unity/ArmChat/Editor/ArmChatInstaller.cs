#if UNITY_EDITOR
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Animations;
using UnityEditor.SceneManagement;
using UnityEngine;
#if VRC_SDK_VRCSDK3
using VRC.SDK3.Avatars.Components;
using VRC.SDK3.Avatars.ScriptableObjects;
using VRC.SDKBase.Editor.BuildPipeline;
using LayerControl = VRC.SDK3.Avatars.Components.VRCAnimatorLayerControl;
#endif

namespace NyrexFur.ArmChat
{
    public class ArmChatInstaller : EditorWindow
    {
        public const string Prefix = "ArmChat_";
        public const string ParamOn = "ArmChat_On";
        public const string ParamMenu = "ArmChat_Menu";
        public const string ParamAlways = "ArmChat_Always";
        public const string MenuTogglePref = "NyrexFur.ArmChat.MenuToggle";
        public const string ParamPacked = "ArmChat_P";
        public const string ObjectName = "ArmChat";
        public const string ShaderName = "!_Nyrex/Avatar/ArmChat";
        public const string MoreName = "ArmChat_More";
        public const string FontName = "NyrexArmChat_Font";
        public const string IconsName = "NyrexArmChat_Icons";
        public const string GeneratedRoot = "Assets/NyrexFur/ArmChat/Generated";
        public const string PlacementPath = "Assets/NyrexFur/ArmChat/Placement.json";
        public const int Cols = 40;
        public const int Rows = 25;
        public const int Bytes = 960;
        public const int Params = Bytes / 3;
        public const float PackScale = 16777216f;
        public const float LineSpacing = 1.25f;
        public const float Padding = 0.015f;

#if VRC_SDK_VRCSDK3
        private VRCAvatarDescriptor avatar;
        private int side;
        private bool menuToggle = true;

        private void OnEnable()
        {
            menuToggle = EditorPrefs.GetBool(MenuTogglePref, true);
        }

        [MenuItem("Tools/NyrexFur/Arm Chat")]
        private static void Open()
        {
            var w = GetWindow<ArmChatInstaller>("Arm Chat");
            w.minSize = new Vector2(360, 330);
        }

        private void OnGUI()
        {
            EditorGUILayout.Space(6);
            EditorGUILayout.LabelField("Arm Chat", EditorStyles.boldLabel);
            EditorGUILayout.Space(4);
            avatar = (VRCAvatarDescriptor)EditorGUILayout.ObjectField("Avatar", avatar, typeof(VRCAvatarDescriptor), true);
            side = EditorGUILayout.Popup("Arm", side, new[] { "Left", "Right" });
            EditorGUI.BeginChangeCheck();
            menuToggle = EditorGUILayout.Toggle("VRChat menu toggle", menuToggle);
            if (EditorGUI.EndChangeCheck())
            {
                EditorPrefs.SetBool(MenuTogglePref, menuToggle);
            }
            EditorGUILayout.HelpBox(
                menuToggle
                    ? "Adds an \"Arm Chat\" toggle to the VRChat menu. It turns the whole window on and off. The button in the program works too."
                    : "No entry in the VRChat menu. The window is only turned on and off in the program.",
                MessageType.None);
            EditorGUILayout.Space(6);
            using (new EditorGUI.DisabledScope(avatar == null))
            {
                if (GUILayout.Button("Install", GUILayout.Height(28)))
                {
                    Install(avatar, side == 0, menuToggle);
                }
                if (GUILayout.Button("Remove"))
                {
                    if (EditorUtility.DisplayDialog("Arm Chat", "Remove Arm Chat from this avatar?", "Remove", "Cancel"))
                    {
                        Remove(avatar, true);
                        EditorUtility.DisplayDialog("Arm Chat", "Removed.", "OK");
                    }
                }
            }
            EditorGUILayout.Space(6);
            EditorGUILayout.HelpBox(
                "Adds a chat window to the forearm, with animations, FX layers, parameters and, if you want, a toggle in the menu. " +
                "All parameters are local only and cost no synced bits. Works with Write Defaults on and off. FX, parameters and menu are backed up to " +
                "Assets/NyrexFur/ArmChat/Generated before anything changes.",
                MessageType.None);
        }

        public static void Install(VRCAvatarDescriptor d, bool left, bool withMenu)
        {
            var animator = d.GetComponent<Animator>();
            if (animator == null || !animator.isHuman)
            {
                EditorUtility.DisplayDialog("Arm Chat", "The avatar needs an Animator with a Humanoid rig.", "OK");
                return;
            }
            var lower = animator.GetBoneTransform(left ? HumanBodyBones.LeftLowerArm : HumanBodyBones.RightLowerArm);
            var hand = animator.GetBoneTransform(left ? HumanBodyBones.LeftHand : HumanBodyBones.RightHand);
            if (lower == null || hand == null)
            {
                EditorUtility.DisplayDialog("Arm Chat", "Lower arm or hand bone not found.", "OK");
                return;
            }
            if (HasOverrideFx(d))
            {
                EditorUtility.DisplayDialog("Arm Chat", "The FX layer uses an Animator Override Controller. Please use a normal Animator Controller there and press Install again. Nothing was changed.", "OK");
                return;
            }
            var shader = Shader.Find(ShaderName);
            var font = FindTexture(FontName);
            var icons = FindTexture(IconsName);
            if (shader == null || font == null || icons == null)
            {
                EditorUtility.DisplayDialog("Arm Chat", "Shader, font or icons are missing. Please copy the whole ArmChat folder.", "OK");
                return;
            }

            ArmFrame(d, lower, hand, left, out Vector3 origin, out Quaternion frame, out float len);
            var file = LoadPlacements(PlacementPath);
            var saved = left ? file.left : file.right;
            var defaults = LoadPlacements(DefaultPlacementPath());
            var fallback = left ? defaults.left : defaults.right;
            var existing = d.GetComponentsInChildren<Transform>(true).FirstOrDefault(t => t.name == ObjectName && t != d.transform);
            Placement placement = null;
            if (existing != null)
            {
                placement = Capture(existing, origin, frame, len);
                if (left)
                {
                    file.left = placement;
                    defaults.left = placement;
                }
                else
                {
                    file.right = placement;
                    defaults.right = placement;
                }
                SavePlacements(file, PlacementPath);
                string defaultPath = DefaultPlacementPath();
                if (defaultPath != null)
                {
                    SavePlacements(defaults, defaultPath);
                }
            }
            else if (saved.valid)
            {
                placement = saved;
            }
            else if (fallback.valid)
            {
                placement = fallback;
            }
            else
            {
                var other = left ? file.right : file.left;
                if (!other.valid)
                {
                    other = left ? defaults.right : defaults.left;
                }
                if (other.valid)
                {
                    placement = Mirror(other);
                }
            }

            Remove(d, false);

            string folder = GeneratedRoot + "/" + Safe(d.gameObject.name);
            EnsureFolder(folder);
            Backup(d, folder);

            var fx = EnsureFx(d, folder);
            var parameters = EnsureParameters(d, folder);
            var menu = withMenu ? EnsureMenu(d, folder) : null;

            var panel = CreatePanel(d, lower, hand, left, shader, font, icons, folder, placement);
            string path = AnimationUtility.CalculateTransformPath(panel.transform, d.transform);

            bool excluded = ExcludeFromOptimizers(d, panel.transform);

            var clips = CreateClips(path, folder);
            AddToFx(d, fx, clips, withMenu);
            AddParameters(parameters, withMenu);
            bool moved = withMenu && AddMenu(menu, folder);

            PrefabUtility.RecordPrefabInstancePropertyModifications(d);
            EditorUtility.SetDirty(d);
            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();

            Selection.activeGameObject = panel;
            EditorGUIUtility.PingObject(panel);

            string msg = "Installed. The window is called \"" + ObjectName + "\" and sits on the forearm. Move, rotate and scale it there.";
            msg += withMenu
                ? "\n\nThe \"Arm Chat\" toggle in the VRChat menu turns the whole window on and off."
                : "\n\nNo toggle in the VRChat menu. Turn the window on and off in the program.";
            if (moved)
            {
                msg += "\n\nYour main menu was full. Its last entry and the Arm Chat toggle are now in the submenu \"More\". Remove puts it back.";
            }
            if (excluded)
            {
                msg += "\n\nd4rk Avatar Optimizer found. The window was added to its exclusions so the chat keeps working after upload.";
            }
            EditorUtility.DisplayDialog("Arm Chat", msg, "OK");
        }

        public static void Remove(VRCAvatarDescriptor d, bool save)
        {
            RemoveOptimizerExclusions(d);
            foreach (var t in d.GetComponentsInChildren<Transform>(true).Where(t => t.name == ObjectName).ToList())
            {
                if (t != null && t != d.transform)
                {
                    Undo.DestroyObjectImmediate(t.gameObject);
                }
            }

            var fx = GetFx(d);
            if (fx != null)
            {
                var removed = new List<int>();
                for (int i = 0; i < fx.layers.Length; i++)
                {
                    if (fx.layers[i].name.StartsWith(Prefix))
                    {
                        removed.Add(i);
                    }
                }
                var controls = FxLayerControls(d).ToList();
                var oldIndex = controls.Select(b => b.layer).ToList();
                foreach (int i in removed)
                {
                    var layer = fx.layers[i];
                    foreach (var st in layer.stateMachine.states)
                    {
                        if (st.state.motion is BlendTree bt)
                        {
                            RemoveTree(bt, AssetDatabase.GetAssetPath(fx));
                        }
                    }
                }
                if (removed.Count > 0)
                {
                    for (int i = removed.Count - 1; i >= 0; i--)
                    {
                        fx.RemoveLayer(removed[i]);
                    }
                    for (int i = 0; i < controls.Count; i++)
                    {
                        int before = removed.Count(r => r < oldIndex[i]);
                        if (before > 0)
                        {
                            controls[i].layer = oldIndex[i] - before;
                            EditorUtility.SetDirty(controls[i]);
                        }
                    }
                    var layers = fx.layers;
                    for (int i = 0; i < layers.Length; i++)
                    {
                        int s0 = layers[i].syncedLayerIndex;
                        if (s0 >= 0)
                        {
                            layers[i].syncedLayerIndex = s0 - removed.Count(r => r < s0);
                        }
                    }
                    fx.layers = layers;
                }
                for (int i = fx.parameters.Length - 1; i >= 0; i--)
                {
                    if (fx.parameters[i].name.StartsWith(Prefix))
                    {
                        fx.RemoveParameter(i);
                    }
                }
                EditorUtility.SetDirty(fx);
            }

            if (d.expressionParameters != null && d.expressionParameters.parameters != null)
            {
                d.expressionParameters.parameters = d.expressionParameters.parameters
                    .Where(p => p == null || p.name == null || !p.name.StartsWith(Prefix))
                    .ToArray();
                EditorUtility.SetDirty(d.expressionParameters);
            }

            RemoveFromMenu(d.expressionsMenu);

            string folder = GeneratedRoot + "/" + Safe(d.gameObject.name);
            AssetDatabase.DeleteAsset(folder + "/ArmChat_Clips.anim");
            AssetDatabase.DeleteAsset(folder + "/ArmChat.mat");

            if (save)
            {
                AssetDatabase.SaveAssets();
            }
        }

        private static void RemoveFromMenu(VRCExpressionsMenu menu)
        {
            if (menu == null || menu.controls == null)
            {
                return;
            }
            for (int i = menu.controls.Count - 1; i >= 0; i--)
            {
                var more = menu.controls[i]?.subMenu;
                string path = more != null ? AssetDatabase.GetAssetPath(more) : null;
                if (string.IsNullOrEmpty(path) || !path.EndsWith("/" + MoreName + ".asset"))
                {
                    continue;
                }
                var back = (more.controls ?? new List<VRCExpressionsMenu.Control>()).Where(c => !IsToggle(c)).ToList();
                menu.controls.RemoveAt(i);
                if (menu.controls.Count + back.Count <= VRCExpressionsMenu.MAX_CONTROLS)
                {
                    menu.controls.InsertRange(i, back);
                    AssetDatabase.DeleteAsset(path);
                }
                else
                {
                    more.controls = back;
                    EditorUtility.SetDirty(more);
                    menu.controls.Insert(i, SubMenuControl(more));
                }
            }
            menu.controls.RemoveAll(IsToggle);
            EditorUtility.SetDirty(menu);
        }

        private static bool IsToggle(VRCExpressionsMenu.Control c)
        {
            return c != null && c.parameter != null && (c.parameter.name == ParamMenu || c.parameter.name == ParamOn);
        }

        private static VRCExpressionsMenu.Control SubMenuControl(VRCExpressionsMenu more)
        {
            return new VRCExpressionsMenu.Control
            {
                name = "More",
                type = VRCExpressionsMenu.Control.ControlType.SubMenu,
                parameter = new VRCExpressionsMenu.Control.Parameter { name = "" },
                subMenu = more,
                subParameters = new VRCExpressionsMenu.Control.Parameter[0],
                labels = new VRCExpressionsMenu.Control.Label[0]
            };
        }

        private static void RemoveTree(BlendTree tree, string fxPath)
        {
            foreach (var child in tree.children)
            {
                if (child.motion is BlendTree sub)
                {
                    RemoveTree(sub, fxPath);
                }
            }
            if (AssetDatabase.GetAssetPath(tree) == fxPath)
            {
                AssetDatabase.RemoveObjectFromAsset(tree);
            }
        }

        private static IEnumerable<(Component c, List<Transform> list, List<bool> children)> OptimizerExclusions(VRCAvatarDescriptor d)
        {
            foreach (var c in d.GetComponentsInChildren<MonoBehaviour>(true))
            {
                if (c == null || c.GetType().Name != "d4rkAvatarOptimizer")
                {
                    continue;
                }
                var type = c.GetType();
                var list = type.GetField("ExcludeTransforms")?.GetValue(c) as List<Transform>;
                if (list == null)
                {
                    continue;
                }
                var children = type.GetField("ExcludeTransformChildren")?.GetValue(c) as List<bool>;
                yield return (c, list, children);
            }
        }

        private static bool ExcludeFromOptimizers(VRCAvatarDescriptor d, Transform panel)
        {
            bool any = false;
            foreach (var (c, list, children) in OptimizerExclusions(d).ToList())
            {
                any = true;
                if (list.Contains(panel))
                {
                    continue;
                }
                Undo.RecordObject(c, "Arm Chat");
                if (children != null && children.Count >= list.Count)
                {
                    children.Insert(list.Count, true);
                }
                list.Add(panel);
                PrefabUtility.RecordPrefabInstancePropertyModifications(c);
                EditorUtility.SetDirty(c);
            }
            return any;
        }

        private static void RemoveOptimizerExclusions(VRCAvatarDescriptor d)
        {
            foreach (var (c, list, children) in OptimizerExclusions(d).ToList())
            {
                bool changed = false;
                for (int i = list.Count - 1; i >= 0; i--)
                {
                    var t = list[i];
                    if (t == null || t.name != ObjectName || !t.IsChildOf(d.transform))
                    {
                        continue;
                    }
                    if (!changed)
                    {
                        Undo.RecordObject(c, "Arm Chat");
                        changed = true;
                    }
                    list.RemoveAt(i);
                    if (children != null && i < children.Count)
                    {
                        children.RemoveAt(i);
                    }
                }
                if (changed)
                {
                    PrefabUtility.RecordPrefabInstancePropertyModifications(c);
                    EditorUtility.SetDirty(c);
                }
            }
        }

        private static Texture2D FindTexture(string name)
        {
            foreach (var guid in AssetDatabase.FindAssets(name + " t:Texture2D"))
            {
                string p = AssetDatabase.GUIDToAssetPath(guid);
                if (Path.GetFileNameWithoutExtension(p) != name)
                {
                    continue;
                }
                var importer = AssetImporter.GetAtPath(p) as TextureImporter;
                if (importer != null)
                {
                    bool dirty = false;
                    if (!importer.mipmapEnabled) { importer.mipmapEnabled = true; dirty = true; }
                    if (!importer.alphaIsTransparency) { importer.alphaIsTransparency = true; dirty = true; }
                    if (importer.wrapMode != TextureWrapMode.Clamp) { importer.wrapMode = TextureWrapMode.Clamp; dirty = true; }
                    if (importer.filterMode != FilterMode.Trilinear) { importer.filterMode = FilterMode.Trilinear; dirty = true; }
                    if (importer.anisoLevel < 4) { importer.anisoLevel = 4; dirty = true; }
                    if (importer.maxTextureSize < 1024) { importer.maxTextureSize = 1024; dirty = true; }
                    if (importer.textureCompression != TextureImporterCompression.CompressedHQ) { importer.textureCompression = TextureImporterCompression.CompressedHQ; dirty = true; }
                    if (importer.streamingMipmaps) { importer.streamingMipmaps = false; dirty = true; }
                    if (dirty)
                    {
                        importer.SaveAndReimport();
                    }
                }
                return AssetDatabase.LoadAssetAtPath<Texture2D>(p);
            }
            return null;
        }

        [Serializable]
        private class Placement
        {
            public bool valid;
            public Vector3 position;
            public Quaternion rotation = Quaternion.identity;
            public float height;
        }

        [Serializable]
        private class PlacementFile
        {
            public Placement left = new Placement();
            public Placement right = new Placement();
        }

        private static string DefaultPlacementPath()
        {
            foreach (var guid in AssetDatabase.FindAssets("ArmChatInstaller t:MonoScript"))
            {
                string path = AssetDatabase.GUIDToAssetPath(guid);
                if (!path.EndsWith("/Editor/ArmChatInstaller.cs"))
                {
                    continue;
                }
                return path.Substring(0, path.Length - "/Editor/ArmChatInstaller.cs".Length) + "/Placement.default.json";
            }
            return null;
        }

        private static PlacementFile LoadPlacements(string path)
        {
            try
            {
                if (path != null && File.Exists(path))
                {
                    var file = JsonUtility.FromJson<PlacementFile>(File.ReadAllText(path));
                    if (file != null)
                    {
                        file.left = file.left ?? new Placement();
                        file.right = file.right ?? new Placement();
                        return file;
                    }
                }
            }
            catch (Exception e)
            {
                Debug.LogWarning("Arm Chat: " + e.Message);
            }
            return new PlacementFile();
        }

        private static void SavePlacements(PlacementFile file, string path)
        {
            EnsureFolder(Path.GetDirectoryName(path).Replace('\\', '/'));
            File.WriteAllText(path, JsonUtility.ToJson(file, true));
            AssetDatabase.ImportAsset(path);
        }

        private static void ArmFrame(VRCAvatarDescriptor d, Transform lower, Transform hand, bool left, out Vector3 origin, out Quaternion frame, out float len)
        {
            len = Mathf.Max(1e-4f, Vector3.Distance(lower.position, hand.position));
            Vector3 along = (hand.position - lower.position).normalized;
            if (along.sqrMagnitude < 0.01f)
            {
                along = left ? -d.transform.right : d.transform.right;
            }
            Vector3 up = Vector3.ProjectOnPlane(d.transform.up, along).normalized;
            Vector3 facing = Vector3.ProjectOnPlane(Vector3.ProjectOnPlane(d.transform.forward, along), up).normalized;
            if (facing.sqrMagnitude < 0.01f)
            {
                facing = Vector3.Cross(up, along).normalized * (left ? 1f : -1f);
            }
            origin = lower.position;
            frame = Quaternion.LookRotation(facing, up);
        }

        private static Placement Capture(Transform panel, Vector3 origin, Quaternion frame, float len)
        {
            var inv = Quaternion.Inverse(frame);
            return new Placement
            {
                valid = true,
                position = inv * (panel.position - origin) / len,
                rotation = inv * panel.rotation,
                height = panel.lossyScale.y / len
            };
        }

        private static Placement Mirror(Placement p)
        {
            return new Placement
            {
                valid = true,
                position = new Vector3(-p.position.x, p.position.y, p.position.z),
                rotation = new Quaternion(p.rotation.x, -p.rotation.y, -p.rotation.z, p.rotation.w),
                height = p.height
            };
        }

        private static GameObject CreatePanel(VRCAvatarDescriptor d, Transform lower, Transform hand, bool left, Shader shader, Texture2D font, Texture2D icons, string folder, Placement placement)
        {
            var go = GameObject.CreatePrimitive(PrimitiveType.Quad);
            DestroyImmediate(go.GetComponent<Collider>());
            go.name = ObjectName;

            ArmFrame(d, lower, hand, left, out Vector3 origin, out Quaternion frame, out float len);
            Vector3 up = frame * Vector3.up;
            Vector3 facing = frame * Vector3.forward;

            float areaH = 1f - 2f * Padding;
            float aspect = areaH * (Cols * 0.5f / Rows) / LineSpacing + 2f * Padding;
            float height;

            if (placement != null && placement.valid)
            {
                height = placement.height * len;
                go.transform.position = origin + frame * (placement.position * len);
                go.transform.rotation = frame * placement.rotation;
            }
            else
            {
                height = len * 0.6f;
                go.transform.position = Vector3.Lerp(lower.position, hand.position, 0.55f) + up * (len * 0.12f + height * 0.5f);
                go.transform.rotation = Quaternion.LookRotation(-facing, up);
            }
            go.transform.SetParent(lower, true);
            float s = Mathf.Max(1e-6f, lower.lossyScale.x);
            go.transform.localScale = new Vector3(height * aspect / s, height / s, 1f);

            var mat = new Material(shader);
            mat.name = "ArmChat";
            mat.SetTexture("_FontTex", font);
            mat.SetTexture("_IconTex", icons);
            mat.SetFloat("_Padding", Padding);
            mat.SetFloat("_LineSpacing", LineSpacing);
            mat.SetFloat("_Installed", Params);
            AssetDatabase.CreateAsset(mat, folder + "/ArmChat.mat");

            var mr = go.GetComponent<MeshRenderer>();
            mr.sharedMaterial = mat;
            mr.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;
            mr.receiveShadows = false;
            mr.lightProbeUsage = UnityEngine.Rendering.LightProbeUsage.Off;
            mr.reflectionProbeUsage = UnityEngine.Rendering.ReflectionProbeUsage.Off;
            mr.allowOcclusionWhenDynamic = false;

            go.SetActive(false);
            Undo.RegisterCreatedObjectUndo(go, "Arm Chat");
            return go;
        }

        private class Clips
        {
            public AnimationClip on;
            public AnimationClip off;
            public AnimationClip[] low = new AnimationClip[Params];
            public AnimationClip[] high = new AnimationClip[Params];
        }

        private static AnimationClip Clip(string name)
        {
            return new AnimationClip { name = name, frameRate = 60f };
        }

        private static Clips CreateClips(string path, string folder)
        {
            var c = new Clips();
            string assetPath = folder + "/ArmChat_Clips.anim";

            c.on = Clip("ArmChat_On");
            c.on.SetCurve(path, typeof(GameObject), "m_IsActive", AnimationCurve.Constant(0f, 1f / 60f, 1f));
            AssetDatabase.CreateAsset(c.on, assetPath);
            c.off = Clip("ArmChat_Off");
            c.off.SetCurve(path, typeof(GameObject), "m_IsActive", AnimationCurve.Constant(0f, 1f / 60f, 0f));
            AssetDatabase.AddObjectToAsset(c.off, assetPath);

            for (int j = 0; j < Params; j++)
            {
                string prop = "material._P" + j;
                c.low[j] = Clip("ArmChat_P" + j + "_Low");
                c.low[j].SetCurve(path, typeof(MeshRenderer), prop, AnimationCurve.Constant(0f, 1f / 60f, 0f));
                AssetDatabase.AddObjectToAsset(c.low[j], assetPath);

                c.high[j] = Clip("ArmChat_P" + j + "_High");
                c.high[j].SetCurve(path, typeof(MeshRenderer), prop, AnimationCurve.Constant(0f, 1f / 60f, PackScale));
                AssetDatabase.AddObjectToAsset(c.high[j], assetPath);
            }
            return c;
        }

        private static AnimatorControllerLayer NewLayer(AnimatorController fx, string name)
        {
            var layer = new AnimatorControllerLayer
            {
                name = name,
                defaultWeight = 1f,
                stateMachine = new AnimatorStateMachine { name = name, hideFlags = HideFlags.HideInHierarchy }
            };
            AssetDatabase.AddObjectToAsset(layer.stateMachine, AssetDatabase.GetAssetPath(fx));
            return layer;
        }

        private static AnimatorState NewState(AnimatorStateMachine sm, string name, Vector3 pos, Motion motion, bool writeDefaults)
        {
            var st = sm.AddState(name, pos);
            st.motion = motion;
            st.writeDefaultValues = writeDefaults;
            return st;
        }

        private static BlendTree Switch(string fxPath, string name, string parameter, Motion low, Motion high)
        {
            var tree = new BlendTree
            {
                name = name,
                blendType = BlendTreeType.Simple1D,
                blendParameter = parameter,
                useAutomaticThresholds = false,
                hideFlags = HideFlags.HideInHierarchy
            };
            AssetDatabase.AddObjectToAsset(tree, fxPath);
            tree.AddChild(low, 0f);
            tree.AddChild(high, 1f);
            return tree;
        }

        private static void AddToFx(VRCAvatarDescriptor d, AnimatorController fx, Clips clips, bool withMenu)
        {
            fx.AddParameter(new AnimatorControllerParameter { name = ParamOn, type = AnimatorControllerParameterType.Float, defaultFloat = 0f });
            fx.AddParameter(new AnimatorControllerParameter { name = ParamAlways, type = AnimatorControllerParameterType.Float, defaultFloat = 1f });
            if (withMenu)
            {
                fx.AddParameter(new AnimatorControllerParameter { name = ParamMenu, type = AnimatorControllerParameterType.Float, defaultFloat = 1f });
            }
            for (int j = 0; j < Params; j++)
            {
                fx.AddParameter(new AnimatorControllerParameter { name = ParamPacked + j, type = AnimatorControllerParameterType.Float, defaultFloat = 0f });
            }

            string fxPath = AssetDatabase.GetAssetPath(fx);
            var root = new BlendTree { name = "ArmChat Window", blendType = BlendTreeType.Direct, hideFlags = HideFlags.HideInHierarchy };
            AssetDatabase.AddObjectToAsset(root, fxPath);
            Motion shown = withMenu ? Switch(fxPath, "ArmChat Menu", ParamMenu, clips.off, clips.on) : (Motion)clips.on;
            root.AddChild(Switch(fxPath, "ArmChat Object", ParamOn, clips.off, shown));
            for (int j = 0; j < Params; j++)
            {
                root.AddChild(Switch(fxPath, "ArmChat P" + j, ParamPacked + j, clips.low[j], clips.high[j]));
            }
            var children = root.children;
            for (int i = 0; i < children.Length; i++)
            {
                children[i].directBlendParameter = i == 0 ? ParamAlways : ParamOn;
            }
            root.children = children;

            var layer = NewLayer(fx, Prefix + "Window");
            var state = NewState(layer.stateMachine, "Window", new Vector3(300, 100, 0), root, true);
            layer.stateMachine.defaultState = state;
            fx.AddLayer(layer);
            EditorUtility.SetDirty(fx);
        }

        private static IEnumerable<AnimatorStateMachine> AllMachines(AnimatorStateMachine sm)
        {
            yield return sm;
            foreach (var child in sm.stateMachines)
            {
                foreach (var m in AllMachines(child.stateMachine))
                {
                    yield return m;
                }
            }
        }

        private static IEnumerable<LayerControl> FxLayerControls(VRCAvatarDescriptor d)
        {
            var seen = new HashSet<AnimatorController>();
            var all = (d.baseAnimationLayers ?? new VRCAvatarDescriptor.CustomAnimLayer[0]).Concat(d.specialAnimationLayers ?? new VRCAvatarDescriptor.CustomAnimLayer[0]);
            foreach (var l in all)
            {
                if (!(l.animatorController is AnimatorController c) || !seen.Add(c))
                {
                    continue;
                }
                foreach (var layer in c.layers)
                {
                    if (layer.stateMachine == null)
                    {
                        continue;
                    }
                    foreach (var m in AllMachines(layer.stateMachine))
                    {
                        var behaviours = m.behaviours.OfType<LayerControl>().Concat(m.states.SelectMany(cs => cs.state.behaviours.OfType<LayerControl>()));
                        foreach (var b in behaviours)
                        {
                            if (b.playable == VRC.SDKBase.VRC_AnimatorLayerControl.BlendableLayer.FX)
                            {
                                yield return b;
                            }
                        }
                    }
                }
            }
        }

        private static void AddParameters(VRCExpressionParameters ep, bool withMenu)
        {
            var list = (ep.parameters ?? new VRCExpressionParameters.Parameter[0]).ToList();
            list.Add(new VRCExpressionParameters.Parameter
            {
                name = ParamOn,
                valueType = VRCExpressionParameters.ValueType.Bool,
                defaultValue = 0f,
                saved = false,
                networkSynced = false
            });
            if (withMenu)
            {
                list.Add(new VRCExpressionParameters.Parameter
                {
                    name = ParamMenu,
                    valueType = VRCExpressionParameters.ValueType.Bool,
                    defaultValue = 1f,
                    saved = true,
                    networkSynced = false
                });
            }
            for (int j = 0; j < Params; j++)
            {
                list.Add(new VRCExpressionParameters.Parameter
                {
                    name = ParamPacked + j,
                    valueType = VRCExpressionParameters.ValueType.Float,
                    defaultValue = 0f,
                    saved = false,
                    networkSynced = false
                });
            }
            ep.parameters = list.ToArray();
            EditorUtility.SetDirty(ep);
        }

        private static bool AddMenu(VRCExpressionsMenu menu, string folder)
        {
            if (menu.controls == null)
            {
                menu.controls = new List<VRCExpressionsMenu.Control>();
            }
            var toggle = new VRCExpressionsMenu.Control
            {
                name = "Arm Chat",
                type = VRCExpressionsMenu.Control.ControlType.Toggle,
                parameter = new VRCExpressionsMenu.Control.Parameter { name = ParamMenu },
                value = 1f,
                subParameters = new VRCExpressionsMenu.Control.Parameter[0],
                labels = new VRCExpressionsMenu.Control.Label[0]
            };
            bool full = menu.controls.Count >= VRCExpressionsMenu.MAX_CONTROLS;
            if (!full)
            {
                menu.controls.Add(toggle);
            }
            else
            {
                int last = menu.controls.Count - 1;
                var more = CreateInstance<VRCExpressionsMenu>();
                more.controls = new List<VRCExpressionsMenu.Control> { menu.controls[last], toggle };
                AssetDatabase.CreateAsset(more, folder + "/" + MoreName + ".asset");
                menu.controls[last] = SubMenuControl(more);
            }
            EditorUtility.SetDirty(menu);
            return full;
        }

        private static bool HasOverrideFx(VRCAvatarDescriptor d)
        {
            return d.baseAnimationLayers != null && d.baseAnimationLayers.Any(l =>
                l.type == VRCAvatarDescriptor.AnimLayerType.FX && !l.isDefault && l.animatorController != null && !(l.animatorController is AnimatorController));
        }

        private static T Editable<T>(T asset, string folder) where T : UnityEngine.Object
        {
            string src = AssetDatabase.GetAssetPath(asset);
            if (string.IsNullOrEmpty(src) || !src.StartsWith("Packages/"))
            {
                return asset;
            }
            string dst = AssetDatabase.GenerateUniqueAssetPath(folder + "/" + Path.GetFileName(src));
            return AssetDatabase.CopyAsset(src, dst) ? AssetDatabase.LoadAssetAtPath<T>(dst) : asset;
        }

        private static void AssignFx(VRCAvatarDescriptor d, AnimatorController fx)
        {
            d.customizeAnimationLayers = true;
            var layers = (d.baseAnimationLayers ?? new VRCAvatarDescriptor.CustomAnimLayer[0]).ToList();
            if (layers.Count == 0)
            {
                foreach (var type in new[]
                {
                    VRCAvatarDescriptor.AnimLayerType.Base, VRCAvatarDescriptor.AnimLayerType.Additive, VRCAvatarDescriptor.AnimLayerType.Gesture,
                    VRCAvatarDescriptor.AnimLayerType.Action
                })
                {
                    layers.Add(new VRCAvatarDescriptor.CustomAnimLayer { type = type, isDefault = true });
                }
            }
            int i = layers.FindIndex(l => l.type == VRCAvatarDescriptor.AnimLayerType.FX);
            var layer = i >= 0 ? layers[i] : new VRCAvatarDescriptor.CustomAnimLayer { type = VRCAvatarDescriptor.AnimLayerType.FX };
            layer.isDefault = false;
            layer.isEnabled = true;
            layer.animatorController = fx;
            if (i >= 0)
            {
                layers[i] = layer;
            }
            else
            {
                layers.Add(layer);
            }
            d.baseAnimationLayers = layers.ToArray();
            EditorUtility.SetDirty(d);
        }

        private static AnimatorController GetFx(VRCAvatarDescriptor d)
        {
            if (d.baseAnimationLayers == null)
            {
                return null;
            }
            foreach (var l in d.baseAnimationLayers)
            {
                if (l.type == VRCAvatarDescriptor.AnimLayerType.FX && !l.isDefault)
                {
                    return l.animatorController as AnimatorController;
                }
            }
            return null;
        }

        private static AnimatorController EnsureFx(VRCAvatarDescriptor d, string folder)
        {
            var fx = GetFx(d);
            if (fx != null)
            {
                var editable = Editable(fx, folder);
                if (editable != fx)
                {
                    AssignFx(d, editable);
                }
                return editable;
            }
            fx = AnimatorController.CreateAnimatorControllerAtPath(folder + "/FX_" + Safe(d.gameObject.name) + ".controller");
            AssignFx(d, fx);
            return fx;
        }

        private static VRCExpressionParameters EnsureParameters(VRCAvatarDescriptor d, string folder)
        {
            d.customExpressions = true;
            if (d.expressionParameters != null)
            {
                d.expressionParameters = Editable(d.expressionParameters, folder);
                return d.expressionParameters;
            }
            var ep = CreateInstance<VRCExpressionParameters>();
            ep.parameters = new VRCExpressionParameters.Parameter[0];
            AssetDatabase.CreateAsset(ep, folder + "/Parameters_" + Safe(d.gameObject.name) + ".asset");
            d.expressionParameters = ep;
            EditorUtility.SetDirty(d);
            return ep;
        }

        private static VRCExpressionsMenu EnsureMenu(VRCAvatarDescriptor d, string folder)
        {
            d.customExpressions = true;
            if (d.expressionsMenu != null)
            {
                d.expressionsMenu = Editable(d.expressionsMenu, folder);
                return d.expressionsMenu;
            }
            var menu = CreateInstance<VRCExpressionsMenu>();
            menu.controls = new List<VRCExpressionsMenu.Control>();
            AssetDatabase.CreateAsset(menu, folder + "/Menu_" + Safe(d.gameObject.name) + ".asset");
            d.expressionsMenu = menu;
            EditorUtility.SetDirty(d);
            return menu;
        }

        private static void Backup(VRCAvatarDescriptor d, string folder)
        {
            string dst = folder + "/Backup_" + DateTime.Now.ToString("yyyy-MM-dd_HH-mm-ss");
            var assets = new List<UnityEngine.Object> { GetFx(d), d.expressionParameters, d.expressionsMenu };
            bool any = false;
            foreach (var a in assets)
            {
                if (a == null)
                {
                    continue;
                }
                string src = AssetDatabase.GetAssetPath(a);
                if (string.IsNullOrEmpty(src))
                {
                    continue;
                }
                if (!any)
                {
                    EnsureFolder(dst);
                    any = true;
                }
                AssetDatabase.CopyAsset(src, dst + "/" + Path.GetFileName(src));
            }
        }

        private static void EnsureFolder(string path)
        {
            string[] parts = path.Split('/');
            string cur = parts[0];
            for (int i = 1; i < parts.Length; i++)
            {
                string next = cur + "/" + parts[i];
                if (!AssetDatabase.IsValidFolder(next))
                {
                    AssetDatabase.CreateFolder(cur, parts[i]);
                }
                cur = next;
            }
        }

        private static string Safe(string name)
        {
            var invalid = Path.GetInvalidFileNameChars();
            var s = new string(name.Select(ch => invalid.Contains(ch) || ch == '/' ? '_' : ch).ToArray()).Trim();
            return string.IsNullOrEmpty(s) ? "Avatar" : s;
        }
#else
        [MenuItem("Tools/NyrexFur/Arm Chat")]
        private static void Open()
        {
            EditorUtility.DisplayDialog("Arm Chat", "The VRChat Avatars SDK is missing in this project.", "OK");
        }
#endif
    }

#if VRC_SDK_VRCSDK3
    [InitializeOnLoad]
    public static class ArmChatUpdateCheck
    {
        private const string AskedKey = "NyrexFur.ArmChat.Asked";

        static ArmChatUpdateCheck()
        {
            EditorApplication.delayCall += Check;
            EditorSceneManager.sceneOpened += (scene, mode) => EditorApplication.delayCall += Check;
        }

        public static Transform OutdatedPanel(VRCAvatarDescriptor d)
        {
            foreach (var renderer in d.GetComponentsInChildren<MeshRenderer>(true))
            {
                var mat = renderer.sharedMaterial;
                if (renderer.transform.name != ArmChatInstaller.ObjectName || mat == null || mat.shader == null || mat.shader.name != ArmChatInstaller.ShaderName)
                {
                    continue;
                }
                if (!mat.HasProperty("_Installed") || mat.GetFloat("_Installed") < ArmChatInstaller.Params)
                {
                    return renderer.transform;
                }
            }
            return null;
        }

        private static void Check()
        {
            if (Application.isBatchMode || EditorApplication.isPlayingOrWillChangePlaymode)
            {
                return;
            }
            foreach (var d in UnityEngine.Object.FindObjectsOfType<VRCAvatarDescriptor>(true))
            {
                var panel = OutdatedPanel(d);
                string key = AskedKey + d.GetInstanceID();
                if (panel == null || SessionState.GetBool(key, false))
                {
                    continue;
                }
                SessionState.SetBool(key, true);
                int choice = EditorUtility.DisplayDialogComplex(
                    "Arm Chat",
                    "Arm Chat was updated, but the avatar \"" + d.gameObject.name + "\" still has the old version. Without this step no chat shows up.\n\n" +
                    "Update the avatar now? Your placement stays. Upload the avatar afterwards.",
                    "Update, with menu toggle", "Later", "Update, program only");
                if (choice == 1)
                {
                    continue;
                }
                var animator = d.GetComponent<Animator>();
                var right = animator != null && animator.isHuman ? animator.GetBoneTransform(HumanBodyBones.RightLowerArm) : null;
                bool left = right == null || !panel.IsChildOf(right);
                EditorPrefs.SetBool(ArmChatInstaller.MenuTogglePref, choice == 0);
                ArmChatInstaller.Install(d, left, choice == 0);
            }
        }
    }

    public class ArmChatUploadCheck : IVRCSDKPreprocessAvatarCallback
    {
        public int callbackOrder => -100000;

        public bool OnPreprocessAvatar(GameObject avatarGameObject)
        {
            if (Application.isPlaying)
            {
                return true;
            }
            var d = avatarGameObject.GetComponent<VRCAvatarDescriptor>();
            if (d == null || ArmChatUpdateCheck.OutdatedPanel(d) == null)
            {
                return true;
            }
            EditorUtility.DisplayDialog(
                "Arm Chat",
                "Upload stopped: Arm Chat on this avatar is still the old version.\n\nOpen Tools > NyrexFur > Arm Chat, press Install and upload again.",
                "OK");
            return false;
        }
    }
#endif
}
#endif
