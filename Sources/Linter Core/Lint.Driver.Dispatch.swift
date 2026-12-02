internal import Environment
public import File_System

extension Lint.Driver {

    public enum Dispatch {}
}

extension Lint.Driver.Dispatch {

    public static func nested(
        at consumerPackageRoot: File.Path,
        arguments: [Swift.String],
        onDispatchError: (Swift.String) -> Void = { _ in }
    ) -> Swift.Int32? {

        let rootString: Swift.String = consumerPackageRoot.string
        guard Lint.Driver.Nested.detect(at: rootString) else {
            return nil
        }
        if let executable: Swift.String = Prebuilt.executable() {
            do throws(Prebuilt.Error) {
                return try Prebuilt.run(
                    executable: executable,
                    arguments: arguments,
                    environment: Environment.Snapshot.current().values
                )
            } catch {
                onDispatchError("\(error)")
                return 1
            }
        }
        do throws(Lint.Driver.Nested.Error) {
            return try Lint.Driver.Nested.dispatch(
                at: rootString,
                arguments: arguments,
                executable: "Lint Runner"
            )
        } catch {
            onDispatchError("\(error)")
            return 1
        }
    }
}
