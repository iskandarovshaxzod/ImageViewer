import AppKit

final class ImageViewer: NSView {
    private let size: CGSize
    private let colors: [[NSColor]]
    
    init(size: CGSize, colors: [[NSColor]]) {
        self.size  = size
        self.colors = colors
        super.init(frame: .zero)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        for y in 0..<Int(size.height) {
            for x in 0..<Int(size.width) {
                let color = colors[y][x]
                context.setFillColor(color.cgColor)
                context.fill(CGRect(x: x, y: y, width: 1, height: 1))
            }
        }
    }
}

func showWindow() {
    
    let (size, colors) = readContentsOfImage(named: "image")
    
    let contentView = ImageViewer(size: size, colors: colors)
    
    let window = NSWindow(
        contentRect: NSRect(x: 0, y: 0, width: size.width, height: size.height),
        styleMask: [.titled, .closable],
        backing: .buffered,
        defer: false
    )
    window.contentView = contentView
    window.title = "Image Viewer"
    window.center()
    window.makeKeyAndOrderFront(nil)

    
    let app = NSApplication.shared
    app.activate(ignoringOtherApps: true)
    app.run()
}

showWindow()

func readContentsOfImage(named: String) -> (size: CGSize, colors: [[NSColor]]) {
    let currentDirectoryPath = FileManager.default.currentDirectoryPath
    let imagePath = currentDirectoryPath + "/" + named + ".pbm"

    let data = try! Data(contentsOf: URL(fileURLWithPath: imagePath))
    var offset = 0

    _ = readLine(from: data, offset: &offset) // here we are ignoring type -> P4
    let dimensions = readLine(from: data, offset: &offset) // here we are getting width and height in string

    let width  = Int(dimensions.components(separatedBy: " ")[0])!
    let height = Int(dimensions.components(separatedBy: " ")[1])!

    var colors = Array(repeating: Array(repeating: NSColor.clear, count: width), count: height)
    var row = 0
    var column = 0

    for byte in data[offset...] {
        for bit in 0..<8 {
            let color = byte & (1 << (7 - bit))
            colors[height - row - 1][column] = (color == 0 ? .white : .black)
            column += 1
            if column == width {
                row += 1
                column = 0
                break
            }
        }
    }
    
    return (CGSize(width: width, height: height), colors)
}

func readLine(from data: Data, offset: inout Int) -> String {
    var str = ""
    while offset < data.count {
        str += String(UnicodeScalar(data[offset]))
        offset += 1
        if data[offset] == 10 {
            offset += 1
            break
        }
    }
    return str
}
