package hongtools.test.util

import std.unittest.testmacro.*
import std.collection.*
import hongtools.macros.util.*

@Test
class TestSplitIdentifierName {
    @TestCase
    func emptyName() {
        @Assert(splitIdentifierName("") |> count, 0)
    }

    @TestCase
    func lowerCamelCase() {
        @Assert(
            splitIdentifierName("lowerCamelCase") |> collectArray,
            ["lower", "camel", "case"]
        )
    }

    @TestCase
    func pascalCase() {
        @Assert(
            splitIdentifierName("PascalCase") |> collectArray,
            ["pascal", "case"]
        )
    }

    @TestCase
    func snakeCase() {
        @Assert(
            splitIdentifierName("snake_case") |> collectArray,
            ["snake", "case"]
        )
    }
}

@Test
class TestCollectLowerCamelCase {
    @TestCase
    func empty() {
        @Assert([""] |> collectLowerCamelCase, "")
    }

    @TestCase
    func singleWord() {
        @Assert(["word"] |> collectLowerCamelCase, "word")
    }

    @TestCase
    func multiWords() {
        @Assert(
            ["hello", "world"] |> collectLowerCamelCase,
            "helloWorld"
        )
        @Assert(
            ["lower", "camel", "case"] |> collectLowerCamelCase,
            "lowerCamelCase"
        )
    }
}

@Test
class TestCollectPascalCase {
    @TestCase
    func empty() {
        @Assert([""] |> collectPascalCamelCase, "")
    }

    @TestCase
    func singleWord() {
        @Assert(["word"] |> collectPascalCamelCase, "Word")
    }

    @TestCase
    func multiWords() {
        @Assert(
            ["hello", "world"] |> collectPascalCamelCase,
            "HelloWorld"
        )
        @Assert(
            ["upper", "camel", "case"] |> collectPascalCamelCase,
            "UpperCamelCase"
        )
    }
}

@Test
class TestSnakeCase {
    @TestCase
    func empty() {
        @Assert([""] |> collectSnakeCase, "")
    }

    @TestCase
    func singleWord() {
        @Assert(["word"] |> collectSnakeCase, "word")
    }

    @TestCase
    func multiWords() {
        @Assert(
            ["hello", "world"] |> collectSnakeCase,
            "hello_world"
        )
        @Assert(
            ["test", "snake", "case"] |> collectSnakeCase,
            "test_snake_case"
        )
    }
}