/// Every sample the generator writes, and the folder each goes in. The folders
/// mirror `Fabric-Samples/Samples`, so generated files can be moved straight in.
/// A new sample needs one line here and one file that builds it.
@MainActor
enum SampleCatalog
{
    struct Folder
    {
        let path: String
        let lessons: [any SampleLesson.Type]
    }

    static let folders: [Folder] = [
        Folder(path: "Getting Started", lessons: [
            WelcomeToFabric.self,
            GraphExecutionBasics.self,
            ColorCodedTypesAndCasting.self,
            CoordinateSystem.self,
            RangeMappingAndMath.self,
            TimeEasingAndTweening.self,
            InputSmoothingAndFiltering.self,
            RoutingWithSwitchAndGate.self,
            WorkingWithArrays.self,
            StreamsAndInstances.self,
            SubgraphsAndCanvasNotes.self,
        ]),
        Folder(path: "Topics/01 - Parameters", lessons: [
            TheBasicTypes.self,
            TurningOneTypeIntoAnother.self,
            ColorsAreFourNumbers.self,
        ]),
        Folder(path: "Topics/02 - Math", lessons: [
            NumberMath.self,
            RemapClampRoundAndWrap.self,
            SineAndCosineMakeCircles.self,
            AddingVectors.self,
            DistanceAndDirection.self,
        ]),
        Folder(path: "Topics/03 - Strings", lessons: [
            FillInTheBlanks.self,
            CutAndJoin.self,
            WhatTimeIsIt.self,
            WordsInThreeDimensions.self,
            DancingLetters.self,
        ]),
        Folder(path: "Topics/04 - Signals and Routing", lessons: [
            PulseAndCount.self,
            FromALevelToASignal.self,
            SampleAndHold.self,
            OnePathOfMany.self,
            AndOrAndDifferent.self,
        ]),
        Folder(path: "Topics/05 - Animation", lessons: [
            AnimatedColorPlane.self,
            AnimationEasing.self,
            TimelineKeyframes.self,
        ]),
        Folder(path: "Topics/06 - Scenes, Geometry and Cameras", lessons: [
            BasicColorPlane.self,
            CustomParametricGeometry.self,
            LoadingAModel.self,
            ThreeDimensionalScene.self,
            PerspectiveAndOrthographic.self,
        ]),
        Folder(path: "Topics/07 - Transforms", lessons: [
            TransformChains.self,
            SolarSystem.self,
            OrbitCamera.self,
        ]),
        Folder(path: "Topics/08 - Orientation", lessons: [
            ThreeWaysToTurn.self,
            LookAtAMovingObject.self,
            FaceTheWayYouTravel.self,
            EyesFollowTheMouse.self,
            ACrowdThatWatches.self,
            SmoothTurns.self,
            ChaseCamera.self,
        ]),
        Folder(path: "Topics/09 - Iteration, Subgraphs and Environments", lessons: [
            IteratorBasics.self,
            IteratingAModel.self,
            DeterminantOfHessiansSubgraph.self,
            ImageBasedLighting.self,
        ]),
        Folder(path: "Topics/10 - Lighting", lessons: [
            ThreeKindsOfLight.self,
            ThreePointLighting.self,
            SpotlightFollowsAnObject.self,
            SoftAndHardShadows.self,
            LightAsAProjector.self,
            MetalAndRoughness.self,
        ]),
        Folder(path: "Topics/11 - Image and Video Processing", lessons: [
            CameraAndImageProcessing.self,
            DeterminantOfHessians.self,
            BlendingTwoImages.self,
            MaskingAnImage.self,
            VideoFeedback.self,
            KaleidoscopeLoop.self,
        ]),
        Folder(path: "Topics/12 - Post Processing", lessons: [
            RenderToImage.self,
            MotionBlur.self,
            Upscaling.self,
        ]),
        Folder(path: "Topics/13 - Points, Streams and Particles", lessons: [
            SlidingSelection.self,
            UnevenTiles.self,
            DistanceAlongALine.self,
            RearrangeAPicture.self,
            BorrowASilhouette.self,
            FitAnything.self,
            SignalAsStructure.self,
            BendExistingGeometry.self,
            SineCosineAndRepeat.self,
            Fountain.self,
            CometInAStorm.self,
            Whirlpool.self,
            WordsIntoDust.self,
            PushAndPull.self,
            LoadAPointCloud.self,
            LoadGaussianSplats.self,
        ]),
        Folder(path: "Topics/14 - Machine Learning", lessons: [
            FaceTracking.self,
            HandTracking.self,
            PinchToPixelate.self,
            VisionLanguageModel.self,
        ]),
    ]
}
