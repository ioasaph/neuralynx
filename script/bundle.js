const luamin = require("./lib/luamin")

const path = require("path")
const fs = require("fs")

const PATH_BUNDLE_IN = "src"
const PATH_BUNDLE_OUT = "dist"

const LOADER_TEMPLATE = fs.readFileSync("./script/loader/template.lua", { encoding: "utf-8" })
const LOADER_LIBS = {
    "base64": fs.readFileSync("./script/loader/base64.lua", { encoding: "utf-8" }),
    "class": fs.readFileSync("./script/loader/class.lua", { encoding: "utf-8" })
}

const FILE_NAME = "neuralynx"
const FILE_INFO = "-- Neuralynx by @ioasaph\n"

// Recursively fetch all file paths in a directory and its subdirectories
function walk(dir, contents = []) {
    for (const file of fs.readdirSync(dir)) {
        const filePath = path.join(dir, file)
        if (fs.statSync(filePath).isDirectory())
            walk(filePath, contents)
        else
            contents.push(filePath)
    }

    return contents
}

// Indent all lines of a string
function indent(str, level) {
    const indentation = ('\t').repeat(level)
    return str.split('\n').map(line => indentation + line).join('\n')
}

// Remove path to input and use forward slash rather than backslash for convenience in code
function getBundlePath(filePath) {
    filePath = filePath.split(path.sep)
    filePath.shift()

    return filePath.join('/')
}

// Import minified libs into the template
function importLibs(source) {
    for (const lib of Object.keys(LOADER_LIBS)) // Not stripped by luamin this way
        source = source.replace(`_LIB("${lib}")`, `(function() ${luamin.minify(LOADER_LIBS[lib])} end)();`)

    return source
}

let contents = walk(PATH_BUNDLE_IN)

let sourceFiles = contents.filter(p => p.endsWith(".lua"))
let resourceFiles = contents.filter(p => !sourceFiles.includes(p))

let source = [
    LOADER_TEMPLATE,
    "\nmodules = {",
        ...sourceFiles.map(p => `\n\t["${getBundlePath(p)}"] = function()\n${indent(fs.readFileSync(p, { encoding: "utf-8" }).trim(), 2)}\n\tend,`),
    "\n}",
    "\n\nresources = {",
        ...resourceFiles.map(p => `\n\t["${getBundlePath(p)}"] = "${fs.readFileSync(p).toString("base64")}",`),
    "\n}",
    `\n\nrequire("init.lua")\n`
]

source = source.join("")

if (fs.existsSync(PATH_BUNDLE_OUT))
    fs.rmSync(PATH_BUNDLE_OUT, { force: true, recursive: true })
fs.mkdirSync(PATH_BUNDLE_OUT)

fs.writeFileSync(path.join(PATH_BUNDLE_OUT, `${FILE_NAME}.lua`),
    FILE_INFO + importLibs(source), { encoding: "utf-8" })
fs.writeFileSync(path.join(PATH_BUNDLE_OUT, `${FILE_NAME}.min.lua`),
    FILE_INFO + importLibs(luamin.minify(source)), { encoding: "utf-8" })

console.log("Finished bundling project!")
