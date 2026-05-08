// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./interfaces/IRegistoVeiculo.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";

contract InspecaoResgisto is AccessControl {
    //Estrutura da inspeção
    struct inspecao {
        uint256 km;
        uint256 dataReg;
        uint256 datafim;
        address centroIns;
    }

    IRegistoVeiculo public registoVeiculo;
    //roles que definem as permições de cada utilizador 
    bytes32 public constant CENTRO_ROLE = keccak256("CENTRO_ROLE");
    bytes32 public constant CONSULTA_ROLE = keccak256("CONSULTA_ROLE");
    
    //Lista de inspeção por veiculo
    mapping(uint256 => inspecao) private inpecoes;
    //Permitir comunicar off-chain o que aconteceu no contrato
    event centroAutorizado(address indexed workshop);
    event centroRemovido(address indexed workshop);
    event revisaoRegis(uint256 indexed vid, uint256 quilometragem, address indexed oficina);

    

    constructor(address registoVeiculoddress) {
    
        require(registoVeiculoddress != address(0), "Endereco invalido");
        registoVeiculo = IRegistoVeiculo(registoVeiculoddress);
        //roles que definem as permições de cada utilizador
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(CENTRO_ROLE, msg.sender);
        _grantRole(CONSULTA_ROLE, msg.sender);
    }
    //função para atribuir o role de Centro Inspeção
    function addCentro(address addr) external onlyRole(DEFAULT_ADMIN_ROLE){
        _grantRole(CENTRO_ROLE, addr);
        _grantRole(CONSULTA_ROLE, addr);
    }
    //função para atribuir o role de Consulta
    function addConsulta(address addr) external onlyRole(DEFAULT_ADMIN_ROLE){
        _grantRole(CONSULTA_ROLE, addr);
    }
    //função para atribuir o role de administrador
    function addAdmin(address addr) external onlyRole(DEFAULT_ADMIN_ROLE){
        _grantRole(DEFAULT_ADMIN_ROLE, addr);
        _grantRole(CONSULTA_ROLE, addr);
    }


    //função para inserir os dados da inspeção
    function addInspecao(
        uint256 vID,
        uint256 quilometragem,
        uint32 tipoIns
    ) external onlyRole(CENTRO_ROLE){
        
        require(registoVeiculo.veiculoAtivo(vID), "Veiculo Invalido");
         uint256 dataValidade;
        //Tipo de Inspeção 1 inspeção com sucesso 
        //Tipo de Inspeção 2 inspeção validada temporaria
        if(tipoIns==1){
            dataValidade = block.timestamp + 365 days;
        }else{
            //tempo necessario para resolver os problemas
            dataValidade = block.timestamp + 90 days;
        }

        inpecoes[vID] = inspecao ({
                            km: quilometragem,
                            dataReg: block.timestamp,
                            datafim: dataValidade,
                            centroIns: msg.sender
                        });

        emit revisaoRegis(vID, quilometragem, msg.sender);
    }

    //função para consultar as inspeções
    function getInspecao(uint256 vID)
        external view onlyRole(CONSULTA_ROLE)
        returns (
            uint256 km,
            uint256 dataReg,
            uint256 datafim,
            address centroIns
        ) 
    {
    
        require(inpecoes[vID].dataReg != 0, "Inpecao nao encontrada");

        inspecao memory r = inpecoes[vID];
        return (r.km, r.dataReg, r.datafim, r.centroIns);
    }
}