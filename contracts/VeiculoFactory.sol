
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "./Veiculo.sol";
import "./Acidente.sol";
import "./MyAccessManager.sol";


contract VeiculoFactory {

    MyAccessManager private accessManager;
    
    
    // guarda a referencia 
    mapping(uint256=> VeiculoContract) private veiculos;
    
    //Permitir comunicar off-chain o que aconteceu no contrato
    event veiculoRegistado(uint256 indexed id, address contrato);
    event sinistroCriado(address veiculo1, address veiculo2);

    constructor(address _accessManager) { 
        accessManager = MyAccessManager(_accessManager);
    }
  

    //função para registar o veiculo 
    function registarVeiculo(uint256 id, uint32 modeloID, uint32 marcaID, address addr) external
    {
        require( accessManager.hasRoleExternal(accessManager.REGISTO_ROLE(), msg.sender) , "utilizador Invalido"); 
        //converte a referencia do contrato para endereço normal e valida se ja existe
        require( address(veiculos[id]) == address(0) , "veiculo ja existe");

        VeiculoContract novoVeiculo = new VeiculoContract(
            id,
            modeloID,
            marcaID,
            addr,
            accessManager
        );
        
        veiculos[id] = novoVeiculo;
        emit veiculoRegistado(id, address(veiculos[id]));
    }


    //função responsavel por registar um sinistro
    function registarSinistro(uint256 veiculo1Id, uint256 veiculo2Id, uint256 dataSinistro, uint32 tipo, uint32 danos) external{
        
        require( accessManager.hasRoleExternal(accessManager.SEGURADORA_ROLE(), msg.sender) , "utilizador Invalido");                        
        
        //Obtem o veiculo 1
        VeiculoContract v1 = veiculos[veiculo1Id];
        //Valida os veiculos enviados
        require( address(v1) != address(0) , "Veiculo 1 Invalido");
        
        VeiculoContract v2;
        //Valida se é um sinistro entre 2 carros
        if(veiculo2Id != 0){
            v2 = veiculos[veiculo1Id];
            require( address(v2) != address(0) , "Veiculo 2 Invalido");
        }
        
        SinistroContract novoSinistro = new SinistroContract(
            dataSinistro,
            tipo,
            danos,
            msg.sender

        );
        

        v1.addSinistro(novoSinistro);

        if(veiculo2Id != 0){
            v2.addSinistro(novoSinistro);
        }

        emit sinistroCriado(address(veiculos[veiculo1Id]), address(veiculos[veiculo2Id]));

    } 

    function getVeiculo(uint256 veiculoId) external view returns (
        address veiculoaddress
        )
    {
        return (address(veiculos[veiculoId]));
    }
   
}
