/// One sample document: the name it is saved under, and the recipe that builds it.
@MainActor
protocol SampleLesson
{
    /// A readable name with its place in the folder, such as "01 - Welcome to Fabric.fabric".
    static var fileName: String { get }

    static func build(_ sample: SampleBuilder) -> SampleBuilder
}
