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
using LayerControl = VRC.SDK3.Avatars.Components.VRCAnimatorLayerControl;
#endif

namespace NyrexFur.ArmChat
{
    public class ArmChatInstaller : EditorWindow
    {
        public const string Prefix = "ArmChat_";
        public const string ParamOn = "ArmChat_On";
        public const string ParamPtr = "ArmChat_Ptr";
        public const string ParamChar = "ArmChat_C";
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
            AddToFx(d, fx, clips);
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
            public AnimationClip nothing;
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

            c.nothing = Clip("ArmChat_Nothing");
            AssetDatabase.CreateAsset(c.nothing, assetPath);

            c.on = Clip("ArmChat_On");
            c.on.SetCurve(path, typeof(GameObject), "m_IsActive", AnimationCurve.Constant(0f, 1f / 60f, 1f));
            AssetDatabase.AddObjectToAsset(c.on, assetPath);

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

        private static void AddToFx(VRCAvatarDescriptor d, AnimatorController fx, Clips clips)
        {
            fx.AddParameter(ParamOn, AnimatorControllerParameterType.Bool);
            fx.AddParameter(ParamPtr, AnimatorControllerParameterType.Int);
            for (int k = 0; k < CharParams; k++)
            {
                fx.AddParameter(ParamChar + k, AnimatorControllerParameterType.Float);
            }

            var ours = new List<AnimatorControllerLayer>();
            var toggle = NewLayer(fx, Prefix + "Toggle");
            var off = NewState(toggle.stateMachine, "Off", new Vector3(300, 100, 0), clips.off, false);
            var on = NewState(toggle.stateMachine, "On", new Vector3(300, 200, 0), clips.on, false);
            toggle.stateMachine.defaultState = off;
            To(off, on).AddCondition(AnimatorConditionMode.If, 0, ParamOn);
            To(on, off).AddCondition(AnimatorConditionMode.IfNot, 0, ParamOn);
            ours.Add(toggle);

            string fxPath = AssetDatabase.GetAssetPath(fx);
            for (int k = 0; k < CharParams; k++)
            {
                string param = ParamChar + k;
                var layer = NewLayer(fx, Prefix + "C" + k);
                var sm = layer.stateMachine;
                var idle = NewState(sm, "Idle", new Vector3(300, 100, 0), clips.nothing, false);
                sm.defaultState = idle;
                AnyTo(sm, idle).AddCondition(AnimatorConditionMode.Equals, 0, ParamPtr);
                for (int p = 1; p <= Pointers; p++)
                {
                    int cell = (p - 1) * CharParams + k;
                    var tree = new BlendTree
                    {
                        name = "ArmChat Char" + cell,
                        blendType = BlendTreeType.Simple1D,
                        blendParameter = param,
                        useAutomaticThresholds = false,
                        hideFlags = HideFlags.HideInHierarchy
                    };
                    AssetDatabase.AddObjectToAsset(tree, fxPath);
                    tree.AddChild(clips.low[cell], -1f);
                    tree.AddChild(clips.high[cell], 1f);
                    var st = NewState(sm, "Block " + p, new Vector3(650, 40 * p, 0), tree, false);
                    st.speed = 0f;
                    AnyTo(sm, st).AddCondition(AnimatorConditionMode.Equals, p, ParamPtr);
                }
                ours.Add(layer);
            }

            var old = fx.layers;
            if (old.Length > 0)
            {
                old[0].defaultWeight = 1f;
            }
            fx.layers = ours.Concat(old).ToArray();
            ShiftLayerIndices(d, 0, ours.Count);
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

        private static void ShiftLayerIndices(VRCAvatarDescriptor d, int from, int delta)
        {
            foreach (var b in FxLayerControls(d).ToList())
            {
                if (b.layer >= from)
                {
                    b.layer += delta;
                    EditorUtility.SetDirty(b);
                }
            }
            var fx = GetFx(d);
            if (fx == null)
            {
                return;
            }
            var layers = fx.layers;
            bool changed = false;
            for (int i = 0; i < layers.Length; i++)
            {
                if (layers[i].syncedLayerIndex >= from)
                {
                    layers[i].syncedLayerIndex += delta;
                    changed = true;
                }
            }
            if (changed)
            {
                fx.layers = layers;
            }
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
