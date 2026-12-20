import Foundation
import SIWCLI

var out = StandardOutput()
exit(CLI.run(Array(CommandLine.arguments.dropFirst()), out: &out))
