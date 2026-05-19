// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/AccessControl.sol";

contract MyAccessManager is AccessControl {

    // ===== ROLES =====
    bytes32 public constant SEGURADORA_ROLE = keccak256("SEGURADORA_ROLE");
    bytes32 public constant INSPECAO_ROLE = keccak256("INSPECAO_ROLE");
    bytes32 public constant REGISTO_ROLE = keccak256("REGISTO_ROLE");
    bytes32 public constant FACTORY_ROLE = keccak256("FACTORY_ROLE");
    bytes32 public constant CONSULTA_ROLE = keccak256("CONSULTA_ROLE");

    constructor() {
        // admin root do sistema
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
    }

    function hasRoleExternal(bytes32 role, address account) external view returns (bool) {
        return hasRole(role, account);
    }
}