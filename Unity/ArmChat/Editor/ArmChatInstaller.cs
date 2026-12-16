#if UNITY_EDITOR
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Animations;
using UnityEngine;
#if VRC_SDK_VRCSDK3
using VRC.SDK3.Avatars.Components;
using VRC.SDK3.Avatars.ScriptableObjects;
using Driver = VRC.SDK3.Avatars.Components.VRCAvatarParameterDriver;
using DriverParameter = VRC.SDKBase.VRC_AvatarParameterDriver.Parameter;
using DriverChange = VRC.SDKBase.VRC_AvatarParameterDriver.ChangeType;
#endif

namespace NyrexFur.ArmChat
{
    public class ArmChatInstaller : EditorWindow
    {
        public const string Prefix = "ArmChat_";
        public const string ParamOn = "ArmChat_On";
        public const string ParamPtr = "ArmChat_Ptr";
        public const string ParamChar = "ArmChat_C";
        public const string ParamCell = "ArmChat_S";
        public const string ParamOne = "ArmChat_One";
        public const string ObjectName = "ArmChat";
        public const string ShaderName = "NyrexFur/ArmChat";
        public const string FontName = "NyrexArmChat_Font";
        public const string GeneratedRoot = "Assets/NyrexFur/ArmChat/Generated";
        public const int Cells = 400;
        public const int Cols = 40;
        public const int CharParams = 16;
        public const int Pointers = Cells / CharParams;
        public const float LineSpacing = 1.25f;
        public const float Padding = 0.06f;

#if VRC_SDK_VRCSDK3
        private VRCAvatarDescriptor avatar;
        private int side;

        [MenuItem("Tools/NyrexFur/Arm Chat")]
        private static void Open()
        {
            var w = GetWindow<ArmChatInstaller>("Arm Chat");
            w.minSize = new Vector2(360, 260);
        }

        private void OnGUI()
        {
            EditorGUILayout.Space(6);
            EditorGUILayout.LabelField("Arm Chat", EditorStyles.boldLabel);
            EditorGUILayout.Space(4);
            avatar = (VRCAvatarDescriptor)EditorGUILayout.ObjectField("Avatar", avatar, typeof(VRCAvatarDescriptor), true);
            side = EditorGUILayout.Popup("Arm", side, new[] { "Left", "Right" });
            EditorGUILayout.Space(6);
            using (new EditorGUI.DisabledScope(avatar == null))
            {
                if (GUILayout.Button("Install", GUILayout.Height(28)))
                {
                    Install(avatar, side == 0);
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
                "Adds a chat window to the forearm, with animations, FX layers, parameters and an \"Arm Chat\" toggle in the menu. " +
                "All 18 parameters are local only and cost no synced bits. Works with Write Defaults on and off. FX, parameters and menu are backed up to " +
                "Assets/NyrexFur/ArmChat/Generated before anything changes.",
                MessageType.None);
        }

        public static void Install(VRCAvatarDescriptor d, bool left)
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
            var shader = Shader.Find(ShaderName);
            var font = FindFont();
            if (shader == null || font == null)
            {
                EditorUtility.DisplayDialog("Arm Chat", "Shader or font is missing. Please copy the whole ArmChat folder.", "OK");
                return;
            }

            Remove(d, false);

            string folder = GeneratedRoot + "/" + Safe(d.gameObject.name);
            EnsureFolder(folder);
            Backup(d, folder);

            var fx = EnsureFx(d, folder);
            var parameters = EnsureParameters(d, folder);
            var menu = EnsureMenu(d, folder);

            var panel = CreatePanel(d, lower, hand, left, shader, font, folder);
            string path = AnimationUtility.CalculateTransformPath(panel.transform, d.transform);

            var clips = CreateClips(path, folder);
            AddToFx(fx, clips);
            AddParameters(parameters);
            bool menuOk = AddMenu(menu);

            EditorUtility.SetDirty(d);
            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();

            Selection.activeGameObject = panel;
            EditorGUIUtility.PingObject(panel);

            string msg = "Installed. The window is called \"" + ObjectName + "\" and sits on the forearm. Move, rotate and scale it there.";
            if (!menuOk)
            {
                msg += "\n\nYour main menu is full, so no toggle was added. Add a toggle for the parameter " + ParamOn + " yourself.";
            }
            EditorUtility.DisplayDialog("Arm Chat", msg, "OK");
        }

        public static void Remove(VRCAvatarDescriptor d, bool save)
        {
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
                for (int i = fx.layers.Length - 1; i >= 0; i--)
                {
                    var layer = fx.layers[i];
                    if (!layer.name.StartsWith(Prefix))
                    {
                        continue;
                    }
                    foreach (var st in layer.stateMachine.states)
                    {
                        if (st.state.motion is BlendTree bt)
                        {
                            RemoveTree(bt, AssetDatabase.GetAssetPath(fx));
                        }
                    }
                    fx.RemoveLayer(i);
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

            if (d.expressionsMenu != null && d.expressionsMenu.controls != null)
            {
                d.expressionsMenu.controls.RemoveAll(c => c != null && c.parameter != null && c.parameter.name == ParamOn);
                EditorUtility.SetDirty(d.expressionsMenu);
            }

            string folder = GeneratedRoot + "/" + Safe(d.gameObject.name);
            AssetDatabase.DeleteAsset(folder + "/ArmChat_Clips.anim");
            AssetDatabase.DeleteAsset(folder + "/ArmChat.mat");

            if (save)
            {
                AssetDatabase.SaveAssets();
            }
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

        private static Texture2D FindFont()
        {
            foreach (var guid in AssetDatabase.FindAssets(FontName + " t:Texture2D"))
            {
                string p = AssetDatabase.GUIDToAssetPath(guid);
                if (Path.GetFileNameWithoutExtension(p) != FontName)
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

        private static GameObject CreatePanel(VRCAvatarDescriptor d, Transform lower, Transform hand, bool left, Shader shader, Texture2D font, string folder)
        {
            var go = GameObject.CreatePrimitive(PrimitiveType.Quad);
            DestroyImmediate(go.GetComponent<Collider>());
            go.name = ObjectName;

            float len = Vector3.Distance(lower.position, hand.position);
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

            float height = len * 0.5f;
            float areaH = 1f - 2f * Padding;
            float aspect = areaH * 2f / LineSpacing + 2f * Padding;

            go.transform.position = Vector3.Lerp(lower.position, hand.position, 0.55f) + up * (len * 0.12f + height * 0.5f);
            go.transform.rotation = Quaternion.LookRotation(-facing, up);
            go.transform.SetParent(lower, true);
            float s = Mathf.Max(1e-6f, lower.lossyScale.x);
            go.transform.localScale = new Vector3(height * aspect / s, height / s, 1f);

            var mat = new Material(shader);
            mat.name = "ArmChat";
            mat.SetTexture("_FontTex", font);
            mat.SetFloat("_Aspect", aspect);
            mat.SetFloat("_Padding", Padding);
            mat.SetFloat("_LineSpacing", LineSpacing);
            SetPlaceholder(mat);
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

        private static float[] Placeholder()
        {
            var values = new float[Cells];
            const int row = 9;
            var codes = new List<int> { 3 };
            foreach (char c in "Arm Chat")
            {
                codes.Add(c == ' ' ? 128 : c + 128);
            }
            codes.Add(':');
            foreach (char c in " waiting for the program...")
            {
                codes.Add(c == ' ' ? 0 : c);
            }
            for (int i = 0; i < codes.Count && i < Cols; i++)
            {
                int code = codes[i];
                values[row * Cols + i] = (code > 127 ? code - 255 : code) / 127f;
            }
            return values;
        }

        private static void SetPlaceholder(Material mat)
        {
            var values = Placeholder();
            for (int i = 0; i < Cells; i++)
            {
                mat.SetFloat("_Char" + i, Mathf.Round(values[i] * 127f));
            }
        }

        private class Clips
        {
            public AnimationClip on;
            public AnimationClip off;
            public AnimationClip[] low = new AnimationClip[Cells];
            public AnimationClip[] high = new AnimationClip[Cells];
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

            for (int i = 0; i < Cells; i++)
            {
                string prop = "material._Char" + i;
                c.low[i] = Clip("ArmChat_Char" + i + "_Low");
                c.low[i].SetCurve(path, typeof(MeshRenderer), prop, AnimationCurve.Constant(0f, 1f / 60f, -127f));
                AssetDatabase.AddObjectToAsset(c.low[i], assetPath);

                c.high[i] = Clip("ArmChat_Char" + i + "_High");
                c.high[i].SetCurve(path, typeof(MeshRenderer), prop, AnimationCurve.Constant(0f, 1f / 60f, 127f));
                AssetDatabase.AddObjectToAsset(c.high[i], assetPath);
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

        private static void CountWriteDefaults(AnimatorStateMachine sm, ref int on, ref int off)
        {
            foreach (var cs in sm.states)
            {
                if (cs.state.writeDefaultValues)
                {
                    on++;
                }
                else
                {
                    off++;
                }
            }
            foreach (var child in sm.stateMachines)
            {
                CountWriteDefaults(child.stateMachine, ref on, ref off);
            }
        }

        private static bool UsesWriteDefaults(AnimatorController fx)
        {
            int on = 0, off = 0;
            foreach (var layer in fx.layers)
            {
                if (layer.stateMachine != null)
                {
                    CountWriteDefaults(layer.stateMachine, ref on, ref off);
                }
            }
            return on > off;
        }

        private static AnimatorStateTransition AnyTo(AnimatorStateMachine sm, AnimatorState dst)
        {
            var t = sm.AddAnyStateTransition(dst);
            t.duration = 0f;
            t.hasExitTime = false;
            t.hasFixedDuration = true;
            t.canTransitionToSelf = false;
            return t;
        }

        private static AnimatorStateTransition To(AnimatorState src, AnimatorState dst)
        {
            var t = src.AddTransition(dst);
            t.duration = 0f;
            t.hasExitTime = false;
            t.hasFixedDuration = true;
            return t;
        }

        private static void AddToFx(AnimatorController fx, Clips clips)
        {
            bool wd = UsesWriteDefaults(fx);
            var placeholder = Placeholder();
            fx.AddParameter(ParamOn, AnimatorControllerParameterType.Bool);
            fx.AddParameter(ParamPtr, AnimatorControllerParameterType.Int);
            for (int k = 0; k < CharParams; k++)
            {
                fx.AddParameter(ParamChar + k, AnimatorControllerParameterType.Float);
            }
            fx.AddParameter(new AnimatorControllerParameter { name = ParamOne, type = AnimatorControllerParameterType.Float, defaultFloat = 1f });
            for (int i = 0; i < Cells; i++)
            {
                fx.AddParameter(new AnimatorControllerParameter { name = ParamCell + i, type = AnimatorControllerParameterType.Float, defaultFloat = placeholder[i] });
            }

            var toggle = NewLayer(fx, Prefix + "Toggle");
            var off = NewState(toggle.stateMachine, "Off", new Vector3(300, 100, 0), clips.off, wd);
            var on = NewState(toggle.stateMachine, "On", new Vector3(300, 200, 0), clips.on, wd);
            toggle.stateMachine.defaultState = off;
            To(off, on).AddCondition(AnimatorConditionMode.If, 0, ParamOn);
            To(on, off).AddCondition(AnimatorConditionMode.IfNot, 0, ParamOn);
            fx.AddLayer(toggle);

            var write = NewLayer(fx, Prefix + "Write");
            var idle = NewState(write.stateMachine, "Idle", new Vector3(300, 100, 0), null, wd);
            write.stateMachine.defaultState = idle;
            AnyTo(write.stateMachine, idle).AddCondition(AnimatorConditionMode.Equals, 0, ParamPtr);
            for (int p = 1; p <= Pointers; p++)
            {
                var st = NewState(write.stateMachine, "Block " + p, new Vector3(650, 40 * p, 0), null, wd);
                AnyTo(write.stateMachine, st).AddCondition(AnimatorConditionMode.Equals, p, ParamPtr);
                var driver = st.AddStateMachineBehaviour<Driver>();
                driver.localOnly = true;
                driver.parameters = new List<DriverParameter>();
                for (int k = 0; k < CharParams; k++)
                {
                    driver.parameters.Add(new DriverParameter
                    {
                        type = DriverChange.Copy,
                        source = ParamChar + k,
                        name = ParamCell + ((p - 1) * CharParams + k)
                    });
                }
            }
            fx.AddLayer(write);

            string fxPath = AssetDatabase.GetAssetPath(fx);
            var root = new BlendTree { name = "ArmChat Text", blendType = BlendTreeType.Direct, hideFlags = HideFlags.HideInHierarchy };
            AssetDatabase.AddObjectToAsset(root, fxPath);
            for (int i = 0; i < Cells; i++)
            {
                var tree = new BlendTree
                {
                    name = "ArmChat Char" + i,
                    blendType = BlendTreeType.Simple1D,
                    blendParameter = ParamCell + i,
                    useAutomaticThresholds = false,
                    hideFlags = HideFlags.HideInHierarchy
                };
                AssetDatabase.AddObjectToAsset(tree, fxPath);
                tree.AddChild(clips.low[i], -1f);
                tree.AddChild(clips.high[i], 1f);
                root.AddChild(tree);
            }
            var children = root.children;
            for (int i = 0; i < children.Length; i++)
            {
                children[i].directBlendParameter = ParamOne;
            }
            root.children = children;

            var text = NewLayer(fx, Prefix + "Text");
            var textState = NewState(text.stateMachine, "Text", new Vector3(300, 100, 0), root, wd);
            text.stateMachine.defaultState = textState;
            fx.AddLayer(text);
            EditorUtility.SetDirty(fx);
        }

        private static void AddParameters(VRCExpressionParameters ep)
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
            list.Add(new VRCExpressionParameters.Parameter
            {
                name = ParamPtr,
                valueType = VRCExpressionParameters.ValueType.Int,
                defaultValue = 0f,
                saved = false,
                networkSynced = false
            });
            for (int k = 0; k < CharParams; k++)
            {
                list.Add(new VRCExpressionParameters.Parameter
                {
                    name = ParamChar + k,
                    valueType = VRCExpressionParameters.ValueType.Float,
                    defaultValue = 0f,
                    saved = false,
                    networkSynced = false
                });
            }
            ep.parameters = list.ToArray();
            EditorUtility.SetDirty(ep);
        }

        private static bool AddMenu(VRCExpressionsMenu menu)
        {
            if (menu.controls == null)
            {
                menu.controls = new List<VRCExpressionsMenu.Control>();
            }
            if (menu.controls.Count >= VRCExpressionsMenu.MAX_CONTROLS)
            {
                return false;
            }
            menu.controls.Add(new VRCExpressionsMenu.Control
            {
                name = "Arm Chat",
                type = VRCExpressionsMenu.Control.ControlType.Toggle,
                parameter = new VRCExpressionsMenu.Control.Parameter { name = ParamOn },
                value = 1f,
                subParameters = new VRCExpressionsMenu.Control.Parameter[0],
                labels = new VRCExpressionsMenu.Control.Label[0]
            });
            EditorUtility.SetDirty(menu);
            return true;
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
                return fx;
            }
            d.customizeAnimationLayers = true;
            fx = AnimatorController.CreateAnimatorControllerAtPath(folder + "/FX_" + Safe(d.gameObject.name) + ".controller");
            var layers = d.baseAnimationLayers;
            for (int i = 0; i < layers.Length; i++)
            {
                if (layers[i].type == VRCAvatarDescriptor.AnimLayerType.FX)
                {
                    layers[i].isDefault = false;
                    layers[i].isEnabled = true;
                    layers[i].animatorController = fx;
                }
            }
            d.baseAnimationLayers = layers;
            EditorUtility.SetDirty(d);
            return fx;
        }

        private static VRCExpressionParameters EnsureParameters(VRCAvatarDescriptor d, string folder)
        {
            if (d.expressionParameters != null)
            {
                return d.expressionParameters;
            }
            d.customExpressions = true;
            var ep = CreateInstance<VRCExpressionParameters>();
            ep.parameters = new VRCExpressionParameters.Parameter[0];
            AssetDatabase.CreateAsset(ep, folder + "/Parameters_" + Safe(d.gameObject.name) + ".asset");
            d.expressionParameters = ep;
            EditorUtility.SetDirty(d);
            return ep;
        }

        private static VRCExpressionsMenu EnsureMenu(VRCAvatarDescriptor d, string folder)
        {
            if (d.expressionsMenu != null)
            {
                return d.expressionsMenu;
            }
            d.customExpressions = true;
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
}
#endif
