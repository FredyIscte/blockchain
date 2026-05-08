// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IRegistoVeiculo {
    function veiculoAtivo(uint256 id) external view returns (bool);
}