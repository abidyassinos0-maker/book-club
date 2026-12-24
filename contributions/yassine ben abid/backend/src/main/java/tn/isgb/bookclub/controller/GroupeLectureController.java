package tn.isgb.bookclub.controller;

import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import tn.isgb.bookclub.dto.GroupeDto;
import tn.isgb.bookclub.dto.GroupeMessageDto;
import tn.isgb.bookclub.dto.GroupeMessageRequest;
import tn.isgb.bookclub.dto.GroupeMembreDto;
import tn.isgb.bookclub.dto.GroupeRequest;
import tn.isgb.bookclub.dto.GroupeSignalementRequest;
import tn.isgb.bookclub.service.GroupeLectureService;

@RestController
@RequestMapping("/api/groupes")
public class GroupeLectureController {
    private final GroupeLectureService service;

    public GroupeLectureController(GroupeLectureService service) { this.service = service; }

    @GetMapping
    public List<GroupeDto> lister(@AuthenticationPrincipal Jwt jwt) { return service.lister(idLecteur(jwt)); }

    @PostMapping
    public ResponseEntity<GroupeDto> creer(@AuthenticationPrincipal Jwt jwt, @RequestBody GroupeRequest requete) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.creer(idLecteur(jwt), requete));
    }

    @PutMapping("/{groupeId}")
    public GroupeDto modifier(@AuthenticationPrincipal Jwt jwt, @PathVariable Long groupeId, @RequestBody GroupeRequest requete) {
        return service.modifier(idLecteur(jwt), groupeId, requete);
    }

    @DeleteMapping("/{groupeId}")
    public ResponseEntity<Void> supprimer(@AuthenticationPrincipal Jwt jwt, @PathVariable Long groupeId) {
        service.supprimer(idLecteur(jwt), groupeId);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/{groupeId}/rejoindre")
    public GroupeDto rejoindre(@AuthenticationPrincipal Jwt jwt, @PathVariable Long groupeId,
            @RequestParam(required = false) String code) {
        return service.rejoindre(idLecteur(jwt), groupeId, code);
    }

    @PostMapping("/invitation/{code}")
    public GroupeDto rejoindreParCode(@AuthenticationPrincipal Jwt jwt, @PathVariable String code) {
        return service.rejoindreParCode(idLecteur(jwt), code);
    }

    @GetMapping("/{groupeId}/messages")
    public List<GroupeMessageDto> messages(@AuthenticationPrincipal Jwt jwt, @PathVariable Long groupeId) {
        return service.consulterMessages(idLecteur(jwt), groupeId);
    }

    @PostMapping("/{groupeId}/messages")
    public ResponseEntity<GroupeMessageDto> envoyerMessage(@AuthenticationPrincipal Jwt jwt,
            @PathVariable Long groupeId, @RequestBody GroupeMessageRequest requete) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(service.envoyerMessage(idLecteur(jwt), groupeId, requete == null ? null : requete.contenu()));
    }

    @GetMapping("/{groupeId}/membres")
    public List<GroupeMembreDto> membres(@AuthenticationPrincipal Jwt jwt, @PathVariable Long groupeId) {
        return service.consulterMembres(idLecteur(jwt), groupeId);
    }

    @PostMapping("/{groupeId}/signalements")
    public ResponseEntity<Void> signaler(@AuthenticationPrincipal Jwt jwt, @PathVariable Long groupeId,
            @RequestBody GroupeSignalementRequest requete) {
        service.signaler(idLecteur(jwt), groupeId, requete);
        return ResponseEntity.status(HttpStatus.CREATED).build();
    }

    @PostMapping("/{groupeId}/invitations")
    public GroupeDto inviter(@AuthenticationPrincipal Jwt jwt, @PathVariable Long groupeId,
            @RequestParam String email) {
        return service.inviter(idLecteur(jwt), groupeId, email);
    }

    @DeleteMapping("/{groupeId}/membres/{membreId}")
    public ResponseEntity<Void> retirerMembre(@AuthenticationPrincipal Jwt jwt,
            @PathVariable Long groupeId, @PathVariable Long membreId) {
        service.retirerMembre(idLecteur(jwt), groupeId, membreId);
        return ResponseEntity.noContent().build();
    }

    @DeleteMapping("/{groupeId}/membres/me")
    public ResponseEntity<Void> quitter(@AuthenticationPrincipal Jwt jwt, @PathVariable Long groupeId) {
        service.quitter(idLecteur(jwt), groupeId);
        return ResponseEntity.noContent().build();
    }

    private Long idLecteur(Jwt jwt) { return Long.valueOf(jwt.getSubject()); }
}
