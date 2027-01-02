// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface IWorkflowDefinitionRegistry {
    struct ExtensionReference {
        bytes32 extensionId;
        address implementation;
        uint64 version;
        bytes32 codeHash;
    }

    struct DefinitionVersion {
        bytes32 definitionId;
        uint64 version;
        bytes32 schemaHash;
        bytes32 transitionGraphHash;
        ExtensionReference[] extensions;
        bool permissionlessCreation;
        bool deprecated;
    }

    error DefinitionAlreadyPublished(bytes32 definitionId, uint64 version);
    error DefinitionNotFound(bytes32 definitionId, uint64 version);
    error InvalidDefinition(bytes32 reason);
    error DuplicateExtension(bytes32 extensionId);
    error UnauthorizedPublisher(address caller);

    event DefinitionPublished(
        bytes32 indexed definitionId,
        uint64 indexed version,
        bytes32 schemaHash,
        bytes32 transitionGraphHash,
        address indexed publisher
    );

    event DefinitionDeprecated(
        bytes32 indexed definitionId,
        uint64 indexed version,
        address indexed deprecatedBy
    );

    function publishDefinition(
        bytes32 definitionId,
        bytes32 schemaHash,
        bytes32 transitionGraphHash,
        ExtensionReference[] calldata extensions,
        bool permissionlessCreation
    ) external returns (uint64 version);

    function deprecateDefinition(bytes32 definitionId, uint64 version) external;

    function getDefinition(bytes32 definitionId, uint64 version)
        external
        view
        returns (DefinitionVersion memory);

    function isPublished(bytes32 definitionId, uint64 version) external view returns (bool);
}
