
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "@openzeppelin/contracts/access/AccessControl.sol";



contract VeiculoRegisto is AccessControl {
    //Estrutura do veiculo
    struct veiculo {
        uint256 vID;
        address owner;
        uint256 dataRegisto;
        uint32 modeloID;
        uint32 marcaID;
        bool ativo;
    }

    // Lista de veiculos
    mapping(uint256=> veiculo) private veiculos;
    
    //Permitir comunicar off-chain o que aconteceu no contrato
    event veiculoRegistado(uint256 id, address indexed owner);
    event veiculoTranferido(uint256 id, address indexed oldOwner, address indexed newOwner);

    //roles que definem as permições de cada utilizador 
    bytes32 public constant REGISTO_ROLE = keccak256("REGISTO_ROLE");
    bytes32 public constant CONSULTA_ROLE = keccak256("CONSULTA_ROLE");

    constructor() {
            //o deployer do contrato é por defeito o admin e tem permissão de registo e consulta
            _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
            _grantRole(REGISTO_ROLE, msg.sender);
            _grantRole(CONSULTA_ROLE, msg.sender);
    }
    
    //função para atribuir o role de Registro
    function addRegisto(address addr) external onlyRole(DEFAULT_ADMIN_ROLE){
        _grantRole(REGISTO_ROLE, addr);
        _grantRole(CONSULTA_ROLE, addr);
    }
    //função para atribuir o role de Administrador
    function addAdmin(address addr) external onlyRole(DEFAULT_ADMIN_ROLE){
        _grantRole(DEFAULT_ADMIN_ROLE, addr);
        _grantRole(CONSULTA_ROLE, addr);
    }
    //função para atribuir o role de Administrador
    function addConsulta(address addr) external onlyRole(DEFAULT_ADMIN_ROLE){
        _grantRole(CONSULTA_ROLE, addr);
    }

    //função para registar o veiculo 
    function registarVeiculo(
        uint256 id,
        uint32 modeloID,
        uint32 marcaID
    ) external onlyRole(REGISTO_ROLE){
        require(!veiculos[id].ativo, "veiculo ja existe");

        veiculos[id] = veiculo({
            vID: id,
            owner: msg.sender,
            dataRegisto: block.timestamp,
            modeloID: modeloID,
            marcaID: marcaID,
            ativo: true
        });

        emit veiculoRegistado(id, msg.sender);
    }
    //função para tranferir o veiculo de dono
    function tranferirVeiculo(uint256 id, address newOwner) external onlyRole(REGISTO_ROLE) {
       //storage indica que vai utilizar os dados guardados no contrato
        veiculo storage v = veiculos[id];

        require(v.ativo, "Veiculo invalido");
       
        address oldOwner = v.owner;
        v.owner = newOwner;

        emit veiculoTranferido(id, oldOwner, newOwner);
    }

    //função para verificar se o carro esta ativo
    function veiculoAtivo(uint256 id) external view returns (bool) {
        return veiculos[id].ativo;
    }
    
    //função para obter os dados do veiculo
    function getVeiculo(uint256 id) external onlyRole(CONSULTA_ROLE) view returns (
        uint256 dataRegisto,
        uint32 modeloID,
        uint32 marcaID,
        bool ativo
        )
    {
        //memory cópia temporária
        veiculo memory v = veiculos[id];
        require(v.ativo, "veiculo Invalido");

        return (
            v.dataRegisto,
            v.modeloID,
            v.marcaID,
            v.ativo
        );
    }
}
